import 'dart:convert';
import 'dart:typed_data';

import '../../../core/db/app_database.dart';

enum RestoreError { notABackup, wrongApp }

class RestoreException implements Exception {
  const RestoreException(this.error);

  final RestoreError error;

  @override
  String toString() => 'RestoreException($error)';
}

/// A checked backup, ready to restore.
class BackupData {
  const BackupData._({
    required this.workers,
    required this.shifts,
    required this.breaks,
    required this.editLogs,
    required this.settings,
  });

  final List<Worker> workers;
  final List<Shift> shifts;
  final List<BreakEntry> breaks;
  final List<ShiftEditLog> editLogs;
  final List<Setting> settings;
}

/// Backup = all rows of all tables in one JSON file. The same format works
/// on Android, iPad (browser), Windows and in tests, and a restore replaces
/// the data in place, so the app never has to be restarted.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const _app = 'toko_frederik';
  static const _format = 1;

  /// The whole database as a backup file.
  Future<Uint8List> export({required DateTime nowUtc}) async {
    final data = await _db.transaction(
      () async => {
        'workers': await _db.select(_db.workers).get(),
        'shifts': await _db.select(_db.shifts).get(),
        'break_entries': await _db.select(_db.breakEntries).get(),
        'shift_edit_logs': await _db.select(_db.shiftEditLogs).get(),
        'settings': await _db.select(_db.settings).get(),
      },
    );
    final json = {
      'app': _app,
      'format': _format,
      'schemaVersion': _db.schemaVersion,
      'createdAt': nowUtc.toUtc().toIso8601String(),
      'tables': {
        for (final e in data.entries)
          e.key: [for (final row in e.value) row.toJson()],
      },
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(json)));
  }

  /// Checks that [bytes] are a backup made by this app and reads it.
  static BackupData parse(Uint8List bytes) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const RestoreException(RestoreError.notABackup);
    }
    if (json is! Map<String, dynamic> || json['app'] != _app) {
      throw const RestoreException(RestoreError.notABackup);
    }
    final format = json['format'];
    final tables = json['tables'];
    if (format is! int || format > _format || tables is! Map<String, dynamic>) {
      throw const RestoreException(RestoreError.wrongApp);
    }
    List<T> rows<T>(String table, T Function(Map<String, dynamic>) fromJson) {
      final list = tables[table];
      if (list is! List) throw const RestoreException(RestoreError.wrongApp);
      try {
        return [for (final r in list) fromJson(r as Map<String, dynamic>)];
      } catch (_) {
        throw const RestoreException(RestoreError.wrongApp);
      }
    }

    return BackupData._(
      workers: rows('workers', Worker.fromJson),
      shifts: rows('shifts', Shift.fromJson),
      breaks: rows('break_entries', BreakEntry.fromJson),
      editLogs: rows('shift_edit_logs', ShiftEditLog.fromJson),
      settings: rows('settings', Setting.fromJson),
    );
  }

  /// Replaces all data with [backup] in one transaction: if anything fails,
  /// the current data stays untouched.
  Future<void> restore(BackupData backup) => _db.transaction(() async {
    await _db.delete(_db.breakEntries).go();
    await _db.delete(_db.shiftEditLogs).go();
    await _db.delete(_db.shifts).go();
    await _db.delete(_db.workers).go();
    await _db.delete(_db.settings).go();
    await _db.batch((b) {
      b.insertAll(_db.workers, backup.workers);
      b.insertAll(_db.shifts, backup.shifts);
      b.insertAll(_db.breakEntries, backup.breaks);
      b.insertAll(_db.shiftEditLogs, backup.editLogs);
      b.insertAll(_db.settings, backup.settings);
    });
  });
}
