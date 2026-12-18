import 'model_values.dart';

class LightReading {
  LightReading({
    this.id,
    required this.plantId,
    required this.lux,
    required DateTime timestamp,
  }) : timestamp = timestamp.toUtc() {
    requirePositive(id, 'id');
    requirePositive(plantId, 'plantId');
    if (!lux.isFinite || lux < 0) {
      throw ArgumentError.value(lux, 'lux', 'Must be finite and non-negative');
    }
  }

  final int? id;
  final int plantId;
  final double lux;
  final DateTime timestamp;

  factory LightReading.fromMap(Map<String, Object?> row) => LightReading(
    id: row['id'] as int?,
    plantId: row['plant_id'] as int,
    lux: (row['lux'] as num).toDouble(),
    timestamp: readTimestamp(row['timestamp']),
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'plant_id': plantId,
    'lux': lux,
    'timestamp': timestamp.microsecondsSinceEpoch,
  };
}
