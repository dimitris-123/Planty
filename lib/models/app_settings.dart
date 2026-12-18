import 'model_values.dart';

class AppSettings {
  const AppSettings({
    this.wateringReminders = true,
    this.weatherAlerts = false,
    this.dailyCareSummary = false,
    this.darkMode = false,
    this.loggedIn = false,
  });

  final bool wateringReminders;
  final bool weatherAlerts;
  final bool dailyCareSummary;
  final bool darkMode;
  final bool loggedIn;

  factory AppSettings.fromMap(Map<String, Object?> row) => AppSettings(
    wateringReminders: readFlag(row['watering_reminders']),
    weatherAlerts: readFlag(row['weather_alerts']),
    dailyCareSummary: readFlag(row['daily_care_summary']),
    darkMode: readFlag(row['dark_mode']),
    loggedIn: readFlag(row['logged_in']),
  );

  Map<String, Object?> toMap() => {
    'id': 1,
    'watering_reminders': wateringReminders ? 1 : 0,
    'weather_alerts': weatherAlerts ? 1 : 0,
    'daily_care_summary': dailyCareSummary ? 1 : 0,
    'dark_mode': darkMode ? 1 : 0,
    'logged_in': loggedIn ? 1 : 0,
  };
}
