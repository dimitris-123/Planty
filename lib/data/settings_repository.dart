import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import '../services/notification_service.dart';

class SettingsRepository {
  const SettingsRepository(this._db);

  final Database _db;

  Future<AppSettings> load() => _read(_db);

  Future<AppSettings> _read(DatabaseExecutor db) async {
    final rows = await db.query('settings', where: 'id = 1');
    return rows.isEmpty
        ? const AppSettings()
        : AppSettings.fromMap(rows.single);
  }

  Future<AppSettings> setLoggedIn(bool value) =>
      _update({'logged_in': value ? 1 : 0});

  Future<AppSettings> updatePreferences({
    bool? wateringReminders,
    bool? weatherAlerts,
    bool? dailyCareSummary,
  }) async {
    final settings = await _update({
      if (wateringReminders != null)
        'watering_reminders': wateringReminders ? 1 : 0,
      if (weatherAlerts != null) 'weather_alerts': weatherAlerts ? 1 : 0,
      if (dailyCareSummary != null)
        'daily_care_summary': dailyCareSummary ? 1 : 0,
    });
    if (wateringReminders != null) {
      await NotificationService.instance.sync(
        _db,
        requestPermission: wateringReminders,
      );
    }
    return settings;
  }

  Future<AppSettings> _update(Map<String, Object?> changes) =>
      _db.transaction((txn) async {
        final current = await _read(txn);
        final row = {...current.toMap(), ...changes};
        await txn.insert(
          'settings',
          row,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        return AppSettings.fromMap(row);
      });
}
