import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/attendance/data/shift_repository.dart';
import '../features/clock/data/clock_service.dart';
import '../features/settings/data/settings_repository.dart';
import '../features/workers/data/worker_repository.dart';
import 'db/app_database.dart';
import 'time/clock.dart';

/// Overridden in main() with the opened database.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final clockProvider = Provider<Clock>((ref) => const Clock());

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final workerRepositoryProvider = Provider(
  (ref) => WorkerRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final shiftRepositoryProvider = Provider(
  (ref) => ShiftRepository(
    ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
  ),
);

final clockServiceProvider = Provider(
  (ref) => ClockService(
    ref.watch(databaseProvider),
    ref.watch(shiftRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);
