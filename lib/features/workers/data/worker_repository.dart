import 'dart:math';

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/time/clock.dart';

enum WorkerError { emptyName, invalidCode, codeTaken, notFound }

class WorkerException implements Exception {
  const WorkerException(this.error);

  final WorkerError error;

  @override
  String toString() => 'WorkerException($error)';
}

/// Workers are never deleted, only deactivated, so their records stay valid.
class WorkerRepository {
  WorkerRepository(this._db, {this._clock = const Clock(), Random? random})
    : _random = random ?? Random.secure();

  final AppDatabase _db;
  final Clock _clock;
  final Random _random;

  static bool isValidCode(String code) => RegExp(r'^\d{4,6}$').hasMatch(code);

  /// Active first, then alphabetical.
  Stream<List<Worker>> watchAll() => _ordered().watch();

  Future<List<Worker>> all() => _ordered().get();

  Future<Worker?> byId(int id) => (_db.select(
    _db.workers,
  )..where((w) => w.id.equals(id))).getSingleOrNull();

  Future<Worker?> findActiveByCode(String code) =>
      (_db.select(_db.workers)
            ..where((w) => w.code.equals(code) & w.isActive.equals(true)))
          .getSingleOrNull();

  Future<bool> isCodeTaken(String code, {int? exceptWorkerId}) async {
    final query = _db.select(_db.workers)..where((w) => w.code.equals(code));
    if (exceptWorkerId != null) {
      query.where((w) => w.id.equals(exceptWorkerId).not());
    }
    return (await query.get()).isNotEmpty;
  }

  /// A random unused code, avoiding easy ones like 1111.
  Future<String> generateUniqueCode({int length = 4}) async {
    final max = pow(10, length).toInt();
    for (var attempt = 0; attempt < 1000; attempt++) {
      final code = _random.nextInt(max).toString().padLeft(length, '0');
      if (code.split('').toSet().length == 1) continue;
      if (!await isCodeTaken(code)) return code;
    }
    // Practically only reachable when nearly all codes are used.
    return generateUniqueCode(length: length + 1);
  }

  Future<int> add({
    required String name,
    required String code,
    int? hourlyRateCents,
  }) async {
    final trimmed = await _check(name, code);
    return _db
        .into(_db.workers)
        .insert(
          WorkersCompanion.insert(
            name: trimmed,
            code: code,
            hourlyRateCents: Value(hourlyRateCents),
            createdAt: _clock.nowUtc(),
          ),
        );
  }

  Future<void> update(
    int id, {
    required String name,
    required String code,
    int? hourlyRateCents,
  }) async {
    final trimmed = await _check(name, code, exceptWorkerId: id);
    final count = await (_db.update(_db.workers)..where((w) => w.id.equals(id)))
        .write(
          WorkersCompanion(
            name: Value(trimmed),
            code: Value(code),
            hourlyRateCents: Value(hourlyRateCents),
          ),
        );
    if (count == 0) throw const WorkerException(WorkerError.notFound);
  }

  Future<void> setActive(int id, {required bool active}) =>
      (_db.update(_db.workers)..where((w) => w.id.equals(id))).write(
        WorkersCompanion(isActive: Value(active)),
      );

  SimpleSelectStatement<$WorkersTable, Worker> _ordered() =>
      _db.select(_db.workers)..orderBy([
        (w) => OrderingTerm.desc(w.isActive),
        (w) => OrderingTerm.asc(w.name.collate(Collate.noCase)),
      ]);

  Future<String> _check(String name, String code, {int? exceptWorkerId}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw const WorkerException(WorkerError.emptyName);
    if (!isValidCode(code)) {
      throw const WorkerException(WorkerError.invalidCode);
    }
    if (await isCodeTaken(code, exceptWorkerId: exceptWorkerId)) {
      throw const WorkerException(WorkerError.codeTaken);
    }
    return trimmed;
  }
}
