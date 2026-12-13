import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shift_clock/core/db/app_database.dart';
import 'package:shift_clock/core/format/duration_format.dart';
import 'package:shift_clock/core/time/amsterdam.dart';
import 'package:shift_clock/features/attendance/domain/shift_with_breaks.dart';
import 'package:shift_clock/features/backup/data/backup_service.dart';
import 'package:shift_clock/features/demo/demo_seed.dart';
import 'package:shift_clock/features/reports/domain/monthly_report.dart';
import 'package:shift_clock/features/reports/export/pdf_exporter.dart';
import 'package:shift_clock/features/reports/export/report_text.dart';
import 'package:shift_clock/features/reports/export/xlsx_exporter.dart';
import 'package:shift_clock/features/settings/data/settings_repository.dart';
import 'package:shift_clock/l10n/app_localizations.dart';

import '../helpers.dart';

void main() {
  Amsterdam.init();
  setUpAll(() => initializeDateFormatting());

  Worker worker(int id, String name, {bool active = true}) => Worker(
    id: id,
    name: name,
    code: '100$id',
    isActive: active,
    createdAt: ams(2026, 1, 1),
  );

  ShiftWithBreaks shift(
    int id,
    int workerId,
    DateTime clockIn,
    DateTime? clockOut, [
    List<TimeRange> breaks = const [],
  ]) {
    final s = shiftOf(
      id: id,
      clockIn: clockIn,
      clockOut: clockOut,
      breaks: breaks,
    );
    return ShiftWithBreaks(s.shift.copyWith(workerId: workerId), s.breaks);
  }

  final sari = worker(1, 'Sari');
  final budi = worker(2, 'Budi');
  final oldie = worker(3, 'Zeynep Ğ', active: false);
  final now = ams(2026, 4, 5, 12);

  final shifts = [
    // Sari, March: 7:30 paid and 7:37 paid.
    shift(1, 1, ams(2026, 3, 2, 9), ams(2026, 3, 2, 17), [
      br(ams(2026, 3, 2, 12), ams(2026, 3, 2, 12, 30)),
    ]),
    shift(2, 1, ams(2026, 3, 3, 9), ams(2026, 3, 3, 17, 7), [
      br(ams(2026, 3, 3, 12), ams(2026, 3, 3, 12, 30)),
    ]),
    // Sari: flagged (3 h break) -> not counted.
    shift(3, 1, ams(2026, 3, 4, 9), ams(2026, 3, 4, 18), [
      br(ams(2026, 3, 4, 12), ams(2026, 3, 4, 15)),
    ]),
    // Budi: night shift 31 March 22:00 - 1 April 02:00 belongs to March.
    shift(4, 2, ams(2026, 3, 31, 22), ams(2026, 4, 1, 2)),
    // Budi: forgot to clock out (still open) -> not counted.
    shift(5, 2, ams(2026, 3, 20, 17), null),
    // Inactive worker with hours in March still appears.
    shift(6, 3, ams(2026, 3, 10, 10), ams(2026, 3, 10, 14)),
    // April shift: not in the March report.
    shift(7, 1, ams(2026, 4, 1, 9), ams(2026, 4, 1, 12)),
  ];

  MonthlyReport march({int rounding = 0}) => MonthlyReport.build(
    year: 2026,
    month: 3,
    workers: [sari, budi, oldie],
    shifts: shifts,
    now: now,
    settings: AppSettings(roundingMinutes: rounding),
  );

  test('totals per worker, flagged and open shifts excluded', () {
    final r = march();
    expect(r.workers.map((w) => w.worker.name), ['Budi', 'Sari', 'Zeynep Ğ']);

    final s = r.workers.firstWhere((w) => w.worker.id == 1);
    expect(s.lines, hasLength(3));
    expect(s.shiftCount, 2);
    expect(s.total, const Duration(hours: 16, minutes: 7));
    expect(s.breaks, const Duration(hours: 1));
    expect(s.paid, const Duration(hours: 15, minutes: 7));

    final b = r.workers.firstWhere((w) => w.worker.id == 2);
    expect(b.shiftCount, 1);
    expect(b.paid, const Duration(hours: 4));

    expect(r.needsFixingCount, 2);
    expect(r.paidTotal, const Duration(hours: 23, minutes: 7));
  });

  test('rounding is applied per shift before adding up', () {
    final s = march(rounding: 15).workers.firstWhere((w) => w.worker.id == 1);
    // 7:30 stays 7:30, 7:37 -> 7:30.
    expect(s.paid, const Duration(hours: 15));
  });

  test('a worker without shifts but active is listed with zero', () {
    final r = MonthlyReport.build(
      year: 2026,
      month: 2,
      workers: [sari, oldie],
      shifts: shifts,
      now: now,
      settings: const AppSettings(),
    );
    expect(r.workers.map((w) => w.worker.name), ['Sari']);
    expect(r.workers.single.paid, Duration.zero);
  });

  group('export', () {
    final l = lookupAppLocalizations(const Locale('nl'));
    final text = ReportText(l, 'nl');

    test('Excel: summary sheet first, one sheet per worker', () {
      final bytes = XlsxExporter.build(march(), text);
      final excel = Excel.decodeBytes(bytes);
      expect(excel.tables.keys.first, 'Overzicht');
      expect(excel.tables.keys, containsAll(['Budi', 'Sari', 'Zeynep Ğ']));

      final rows = excel.tables['Overzicht']!.rows;
      String cell(List<Data?> row, int i) => '${row[i]?.value ?? ''}';
      final sariRow = rows.firstWhere((r) => cell(r, 0) == 'Sari');
      expect(cell(sariRow, 1), '2');
      expect(cell(sariRow, 4), '15:07');
      expect(cell(sariRow, 5), '15.12');
      expect(
        rows.any((r) => cell(r, 0).contains('2 diensten zijn open')),
        isTrue,
      );

      final detail = excel.tables['Sari']!.rows;
      expect(detail.any((r) => cell(r, 8).contains('telt niet mee')), isTrue);
    });

    test('PDF: valid document, unusual characters do not break it', () async {
      final bytes = await PdfExporter.build(march(), text);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(1000));
    });

    test('PDF overview: name, total time, breaks and paid hours', () {
      final r = march();
      final rows = PdfExporter.rows(r, text);
      final withHours = r.workers.where((w) => w.lines.isNotEmpty);
      expect(rows, hasLength(withHours.length + 1));
      expect(rows.every((row) => row.length == 4), isTrue);
      final first = withHours.first;
      expect(rows.first, [
        first.worker.name,
        formatHhMm(first.total),
        formatHhMm(first.breaks),
        text.hours(first.paid),
      ]);
      expect(rows.last.first, text.l.reportTotal);
      expect(rows.last.last, text.hours(r.paidTotal));
    });

    test('hours use a comma in Dutch and a dot in English', () async {
      const d = Duration(hours: 118, minutes: 6);
      expect(ReportText(text.l, 'nl').hours(d), '118,10');
      expect(ReportText(text.l, 'en').hours(d), '118.10');
    });
  });

  group('backup', () {
    test('export -> parse -> restore brings back all data', () async {
      final source = memoryDatabase();
      final now = ams(2026, 11, 3, 12);
      await DemoSeed(source, nowUtc: now).run();
      final bytes = await BackupService(source).export(nowUtc: now);
      final workers = await source.select(source.workers).get();
      final shifts = await source.select(source.shifts).get();
      final breaks = await source.select(source.breakEntries).get();
      await source.close();

      final target = memoryDatabase();
      await target
          .into(target.workers)
          .insert(
            WorkersCompanion.insert(
              name: 'Old',
              code: '9999',
              createdAt: ams(2026, 1, 1),
            ),
          );
      await BackupService(target).restore(BackupService.parse(bytes));

      expect(await target.select(target.workers).get(), workers);
      expect(await target.select(target.shifts).get(), shifts);
      expect(await target.select(target.breakEntries).get(), breaks);
      await target.close();
    });

    test('random files and other JSON are refused', () {
      expect(
        () => BackupService.parse(Uint8List.fromList(List.filled(200, 7))),
        throwsA(isA<RestoreException>()),
      );
      expect(
        () => BackupService.parse(
          Uint8List.fromList(utf8.encode('{"app": "other", "tables": {}}')),
        ),
        throwsA(isA<RestoreException>()),
      );
      expect(
        () => BackupService.parse(
          Uint8List.fromList(
            utf8.encode('{"app": "shift_clock", "format": 1, "tables": {}}'),
          ),
        ),
        throwsA(isA<RestoreException>()),
      );
    });
  });
}
