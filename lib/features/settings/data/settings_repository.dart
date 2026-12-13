import '../../../core/app_info.dart';
import '../../../core/db/app_database.dart';
import '../../../core/security/pin_hasher.dart';
import '../../attendance/domain/attention_rules.dart';

abstract final class SettingKeys {
  static const restaurantName = 'restaurantName';
  static const locale = 'locale';
  static const pinHash = 'pinHash';
  static const roundingMinutes = 'roundingMinutes';
  static const maxOpenShiftMinutes = 'maxOpenShiftMinutes';
  static const maxBreakMinutes = 'maxBreakMinutes';
  static const noBreakWarnMinutes = 'noBreakWarnMinutes';
  static const lastBackupAt = 'lastBackupAt';
}

const allowedRoundingMinutes = [0, 1, 5, 15];
const supportedLocales = ['nl', 'en'];

class AppSettings {
  const AppSettings({
    this.restaurantName = appName,
    this.localeCode = 'nl',
    this.roundingMinutes = 0,
    this.limits = const AttentionLimits(),
    this.hasPin = false,
    this.lastBackupAt,
  });

  final String restaurantName;
  final String localeCode;
  final int roundingMinutes;
  final AttentionLimits limits;
  final bool hasPin;
  final DateTime? lastBackupAt;
}

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Future<AppSettings> load() async =>
      _parse(await _db.select(_db.settings).get());

  Stream<AppSettings> watch() => _db.select(_db.settings).watch().map(_parse);

  Future<void> setRestaurantName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Restaurant name is empty');
    return _put(SettingKeys.restaurantName, trimmed);
  }

  Future<void> setLocale(String code) {
    if (!supportedLocales.contains(code)) {
      throw ArgumentError.value(code, 'code', 'Unsupported locale');
    }
    return _put(SettingKeys.locale, code);
  }

  Future<void> setRoundingMinutes(int minutes) {
    if (!allowedRoundingMinutes.contains(minutes)) {
      throw ArgumentError.value(minutes, 'minutes', 'Unsupported rounding');
    }
    return _put(SettingKeys.roundingMinutes, '$minutes');
  }

  Future<void> setLimits(AttentionLimits limits) => _db.transaction(() async {
    await _put(
      SettingKeys.maxOpenShiftMinutes,
      '${limits.maxOpenShift.inMinutes}',
    );
    await _put(SettingKeys.maxBreakMinutes, '${limits.maxBreak.inMinutes}');
    await _put(
      SettingKeys.noBreakWarnMinutes,
      '${limits.noBreakWarn.inMinutes}',
    );
  });

  /// Owner PIN: 4-6 digits, stored only as a salted PBKDF2 hash.
  Future<void> setPin(String pin) {
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      throw ArgumentError('PIN must be 4-6 digits');
    }
    return _put(SettingKeys.pinHash, PinHasher.hash(pin));
  }

  Future<bool> verifyPin(String pin) async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals(SettingKeys.pinHash))).getSingleOrNull();
    return row != null && PinHasher.verify(pin, row.value);
  }

  Future<void> markBackedUp(DateTime atUtc) =>
      _put(SettingKeys.lastBackupAt, atUtc.toUtc().toIso8601String());

  Future<void> _put(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  static AppSettings _parse(List<Setting> rows) {
    final map = {for (final r in rows) r.key: r.value};
    const defaults = AppSettings();
    int? asInt(String key) => int.tryParse(map[key] ?? '');
    Duration minutes(String key, Duration fallback) {
      final v = asInt(key);
      return v == null ? fallback : Duration(minutes: v);
    }

    return AppSettings(
      restaurantName:
          map[SettingKeys.restaurantName] ?? defaults.restaurantName,
      localeCode: map[SettingKeys.locale] ?? defaults.localeCode,
      roundingMinutes:
          asInt(SettingKeys.roundingMinutes) ?? defaults.roundingMinutes,
      limits: AttentionLimits(
        maxOpenShift: minutes(
          SettingKeys.maxOpenShiftMinutes,
          defaults.limits.maxOpenShift,
        ),
        maxBreak: minutes(
          SettingKeys.maxBreakMinutes,
          defaults.limits.maxBreak,
        ),
        noBreakWarn: minutes(
          SettingKeys.noBreakWarnMinutes,
          defaults.limits.noBreakWarn,
        ),
      ),
      hasPin: map.containsKey(SettingKeys.pinHash),
      lastBackupAt: DateTime.tryParse(map[SettingKeys.lastBackupAt] ?? ''),
    );
  }
}
