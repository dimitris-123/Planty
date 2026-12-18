import 'model_values.dart';

class Plant {
  Plant({
    this.id,
    required String name,
    required String room,
    required String species,
    this.photoPath,
    this.note,
    required this.wateringIntervalDays,
    required this.reminderEnabled,
    required DateTime createdAt,
  }) : name = name.trim(),
       room = room.trim(),
       species = species.trim(),
       createdAt = createdAt.toUtc() {
    requirePositive(id, 'id');
    requirePositive(wateringIntervalDays, 'wateringIntervalDays');
    if (this.name.isEmpty || this.room.isEmpty || this.species.isEmpty) {
      throw ArgumentError('Name, room and species are required');
    }
  }

  /// SQLite assigns the ID on insert when omitted.
  final int? id;
  final String name;
  final String room;
  final String species;
  final String? photoPath;
  final String? note;
  final int wateringIntervalDays;
  final bool reminderEnabled;
  final DateTime createdAt;

  factory Plant.fromMap(Map<String, Object?> row) => Plant(
    id: row['id'] as int?,
    name: row['name'] as String,
    room: row['room'] as String,
    species: row['species'] as String,
    photoPath: row['photo_path'] as String?,
    note: row['note'] as String?,
    wateringIntervalDays: row['watering_interval_days'] as int,
    reminderEnabled: readFlag(row['reminder_enabled']),
    createdAt: readTimestamp(row['created_at']),
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'room': room,
    'species': species,
    'photo_path': photoPath,
    'note': note,
    'watering_interval_days': wateringIntervalDays,
    'reminder_enabled': reminderEnabled ? 1 : 0,
    'created_at': createdAt.microsecondsSinceEpoch,
  };
}
