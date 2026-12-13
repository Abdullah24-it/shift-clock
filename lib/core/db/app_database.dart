import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

const databaseName = 'toko_frederik';

@DriftDatabase(tables: [Workers, Shifts, BreakEntries, ShiftEditLogs, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The on-device database: app documents dir / toko_frederik.sqlite, or
  /// in a browser the site's own storage (OPFS / IndexedDB). The web build
  /// needs web/sqlite3.wasm and web/drift_worker.js (see README).
  factory AppDatabase.open() => AppDatabase(
    driftDatabase(
      name: databaseName,
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // A shift can have at most one break that is still running.
      await customStatement(
        'CREATE UNIQUE INDEX one_open_break_per_shift '
        'ON break_entries (shift_id) WHERE break_end IS NULL',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
