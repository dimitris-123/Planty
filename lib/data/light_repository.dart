import 'package:sqflite/sqflite.dart';

import '../models/light_reading.dart';
import '../models/model_values.dart';

class LightRepository {
  const LightRepository(this._db);
  final DatabaseExecutor _db;

  /// Call once at the end of a sample window, with readings for one plant.
  Future<int?> saveSample(
    int plantId,
    Iterable<double> samples, {
    DateTime? timestamp,
  }) async {
    requirePositive(plantId, 'plantId');
    final values = samples.where((lux) => lux.isFinite && lux >= 0).toList()
      ..sort();
    if (values.isEmpty) return null;
    final mid = values.length ~/ 2;
    final lux = values.length.isOdd
        ? values[mid]
        : values[mid - 1] + (values[mid] - values[mid - 1]) / 2;
    final reading = LightReading(
      plantId: plantId,
      lux: lux,
      timestamp: timestamp ?? DateTime.now(),
    );
    return _db.insert('light_readings', reading.toMap());
  }

  Future<List<LightReading>> history(int plantId) async {
    requirePositive(plantId, 'plantId');
    final rows = await _db.query(
      'light_readings',
      where: 'plant_id = ?',
      whereArgs: [plantId],
      orderBy: 'timestamp DESC, id DESC',
    );
    return rows.map(LightReading.fromMap).toList(growable: false);
  }
}
