import 'package:drift/drift.dart';

// All DateTime columns hold instants (stored by drift as unix seconds, UTC).
// Display conversion to Europe/Amsterdam happens in core/time/amsterdam.dart.

class Workers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get code => text().withLength(min: 4, max: 6).unique()();

  /// Reference only, never used in calculations.
  IntColumn get hourlyRateCents => integer().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

@TableIndex(name: 'shifts_worker_clock_in', columns: {#workerId, #clockIn})
class Shifts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workerId => integer().references(Workers, #id)();
  DateTimeColumn get clockIn => dateTime()();
  DateTimeColumn get clockOut => dateTime().nullable()();
  BoolColumn get isManuallyEdited =>
      boolean().withDefault(const Constant(false))();

  /// Set when the admin confirms a long break / no-break shift is correct.
  DateTimeColumn get attentionAcknowledgedAt => dateTime().nullable()();

  /// Soft delete for accidental shifts; voided shifts are ignored everywhere.
  DateTimeColumn get voidedAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
}

@TableIndex(name: 'break_entries_shift', columns: {#shiftId})
class BreakEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shiftId =>
      integer().references(Shifts, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get breakStart => dateTime()();
  DateTimeColumn get breakEnd => dateTime().nullable()();
}

class ShiftEditLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shiftId => integer().references(Shifts, #id)();

  /// created | updated | acknowledged | voided
  TextColumn get action => text()();

  /// JSON snapshot of the shift and its breaks. Never contains worker codes.
  TextColumn get oldValues => text().nullable()();
  TextColumn get newValues => text()();
  TextColumn get reason => text()();
  DateTimeColumn get editedAt => dateTime()();
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
