import 'package:drift/drift.dart';

import 'database.dart';

enum AppThemeMode { system, light, dark }

class AppSettings {
  const AppSettings({
    this.onboarded = false,
    this.theme = AppThemeMode.system,
    this.currency = defaultCurrency,
  });

  static const defaultCurrency = 'Rs';

  final bool onboarded;

  final AppThemeMode theme;
  final String currency;

  AppSettings copyWith({
    bool? onboarded,
    AppThemeMode? theme,
    String? currency,
  }) => AppSettings(
    onboarded: onboarded ?? this.onboarded,
    theme: theme ?? this.theme,
    currency: currency ?? this.currency,
  );
}

class SettingsRepository {
  SettingsRepository(this._db);
  final AppDatabase _db;

  Future<AppSettings> load() async {
    final rows = await _db.select(_db.settingRows).get();
    final m = {for (final r in rows) r.key: r.value};
    return AppSettings(
      onboarded: m['onboarded'] == 'true',
      theme: AppThemeMode.values.asNameMap()[m['theme']] ?? AppThemeMode.system,
      currency: m['currency'] ?? AppSettings.defaultCurrency,
    );
  }

  Future<void> save(AppSettings s) => _db.batch(
    (b) => b.insertAll(_db.settingRows, [
      _row('onboarded', '${s.onboarded}'),
      _row('theme', s.theme.name),
      _row('currency', s.currency),
    ], mode: InsertMode.insertOrReplace),
  );

  SettingRowsCompanion _row(String key, String value) =>
      SettingRowsCompanion.insert(key: key, value: value);
}
