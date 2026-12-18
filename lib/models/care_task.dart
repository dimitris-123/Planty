import 'model_values.dart';

enum CareTaskType { watering, soilCheck, healthCheck }

class CareTask {
  CareTask({
    this.id,
    required this.plantId,
    required this.type,
    required DateTime scheduledAt,
    DateTime? completedAt,
  }) : scheduledAt = scheduledAt.toUtc(),
       completedAt = completedAt?.toUtc() {
    requirePositive(id, 'id');
    requirePositive(plantId, 'plantId');
  }

  final int? id;
  final int plantId;
  final CareTaskType type;
  final DateTime scheduledAt;
  final DateTime? completedAt;

  factory CareTask.fromMap(Map<String, Object?> row) => CareTask(
    id: row['id'] as int?,
    plantId: row['plant_id'] as int,
    type: CareTaskType.values.byName(row['type'] as String),
    scheduledAt: readTimestamp(row['scheduled_at']),
    completedAt: row['completed_at'] == null
        ? null
        : readTimestamp(row['completed_at']),
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'plant_id': plantId,
    'type': type.name,
    'scheduled_at': scheduledAt.microsecondsSinceEpoch,
    'completed_at': completedAt?.microsecondsSinceEpoch,
  };
}
