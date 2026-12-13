import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../core/db/app_database.dart';

enum RestoreError { notADatabase, wrongApp }

class RestoreException implements Exception {
  const RestoreException(this.error);

  final RestoreError error;

  @override
  String toString() => 'RestoreException($error)';
}

/// Backup = a consistent copy of the whole database file.
/// Restore is staged and applied at the next app start, so the database is
/// never swapped while it is open.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const _restoreSuffix = '.restore';
  static const _requiredTables = {
    'workers',
    'shifts',
    'break_entries',
    'shift_edit_logs',
    'settings',
  };

  /// Writes a copy of the live database to [target] (overwritten).
  Future<File> writeBackup(File target) async {
    if (await target.exists()) await target.delete();
    // VACUUM INTO produces a clean, consistent copy even while in use.
    await _db.customStatement('VACUUM INTO ?', [target.path]);
    return target;
  }

  /// Checks that [bytes] are a database made by this app.
  static void validate(Uint8List bytes, {required Directory tempDir}) {
    const magic = 'SQLite format 3';
    if (bytes.length < 100 ||
        String.fromCharCodes(bytes.sublist(0, magic.length)) != magic) {
      throw const RestoreException(RestoreError.notADatabase);
    }
    final file = File(
      p.join(tempDir.path, 'restore_check_${bytes.length}.sqlite'),
    );
    file.writeAsBytesSync(bytes, flush: true);
    try {
      final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
      try {
        final tables = db
            .select("SELECT name FROM sqlite_master WHERE type = 'table'")
            .map((r) => r['name'] as String)
            .toSet();
        if (!tables.containsAll(_requiredTables)) {
          throw const RestoreException(RestoreError.wrongApp);
        }
      } finally {
        db.close();
      }
    } on SqliteException {
      throw const RestoreException(RestoreError.notADatabase);
    } finally {
      if (file.existsSync()) file.deleteSync();
    }
  }

  /// Validates [bytes] and places them next to the live database; they
  /// replace it on the next start ([applyPendingRestore]).
  static Future<void> stageRestore(Uint8List bytes) async {
    validate(bytes, tempDir: await getTemporaryDirectory());
    final dbFile = await _databaseFile();
    await File('${dbFile.path}$_restoreSuffix')
        .writeAsBytes(bytes, flush: true);
  }

  /// Called in main() before the database is opened.
  /// The replaced database is kept as `*.before-restore` just in case.
  static Future<bool> applyPendingRestore() async {
    final dbFile = await _databaseFile();
    final pending = File('${dbFile.path}$_restoreSuffix');
    if (!await pending.exists()) return false;
    if (await dbFile.exists()) {
      await dbFile.rename('${dbFile.path}.before-restore');
    }
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final f = File('${dbFile.path}$suffix');
      if (await f.exists()) await f.delete();
    }
    await pending.rename(dbFile.path);
    return true;
  }

  /// Same location drift_flutter uses for `driftDatabase(name: ...)`.
  static Future<File> _databaseFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, '$databaseName.sqlite'));
  }
}
