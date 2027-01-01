import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

typedef LocalWeather = ({
  String location,
  double? temperatureC,
  int? humidityPercent,
  int? weatherCode,
});

abstract final class WeatherService {
  static const _timeout = Duration(seconds: 8);

  static Future<Position?> _permittedPosition() async {
    try {
      final permission = await Geolocator.checkPermission().timeout(_timeout);
      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        return await Geolocator.getCurrentPosition(
          // Use available Android providers without prompting to enable GPS.
          locationSettings: AndroidSettings(
            forceLocationManager: true,
            accuracy: LocationAccuracy.low,
            timeLimit: _timeout,
          ),
        );
      }
    } on Exception {
      // Location is optional, including when its platform service is disabled.
    } on UnsupportedError {
      return null;
    }
    return null;
  }

  static Future<LocalWeather> load() async {
    final position = await _permittedPosition();
    final location = position == null
        ? 'Athens, Greece (default)'
        : 'Current location';
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': (position?.latitude ?? 37.98).toStringAsFixed(2),
      'longitude': (position?.longitude ?? 23.73).toStringAsFixed(2),
      'current': 'temperature_2m,relative_humidity_2m,weather_code',
    });
    final client = http.Client();
    try {
      final response = await client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw http.ClientException('Weather unavailable', uri);
      }
      if (jsonDecode(response.body)
          case {
            'current': {
              'temperature_2m': final num temperature,
              'relative_humidity_2m': final int humidity,
              'weather_code': final int code,
            },
          }
          when temperature.isFinite && humidity >= 0 && humidity <= 100) {
        return (
          location: location,
          temperatureC: temperature.toDouble(),
          humidityPercent: humidity,
          weatherCode: code,
        );
      }
    } on Exception {
      // A weather failure leaves the care calendar usable.
    } finally {
      client.close();
    }
    return (
      location: location,
      temperatureC: null,
      humidityPercent: null,
      weatherCode: null,
    );
  }
}
