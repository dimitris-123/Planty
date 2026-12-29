import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';
import '../models/app_settings.dart';

class SessionService extends ChangeNotifier {
  SessionService._(this._repository, this._settings);

  static const demoUsername = 'demo';
  static const demoPassword = 'planty-demo';

  final SettingsRepository _repository;
  AppSettings _settings;
  AppSettings get settings => _settings;

  static Future<SessionService> load(SettingsRepository repository) async =>
      SessionService._(repository, await repository.load());

  Future<bool> login(String username, String password) async {
    if (username != demoUsername || password != demoPassword) return false;
    _publish(await _repository.setLoggedIn(true));
    return true;
  }

  Future<void> logout() async => _publish(await _repository.setLoggedIn(false));

  Future<void> updatePreferences({
    bool? wateringReminders,
    bool? weatherAlerts,
    bool? dailyCareSummary,
  }) async => _publish(
    await _repository.updatePreferences(
      wateringReminders: wateringReminders,
      weatherAlerts: weatherAlerts,
      dailyCareSummary: dailyCareSummary,
    ),
  );

  void _publish(AppSettings settings) {
    _settings = settings;
    notifyListeners();
  }
}
