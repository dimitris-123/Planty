import 'package:sqflite/sqflite.dart';

import '../models/model_values.dart';
import '../models/plant.dart';
import 'care_repository.dart';

class PlantRepository {
  PlantRepository(this._db);

  final DatabaseExecutor _db;

  /// Shares this repository's connection, including its current transaction.
  CareRepository get care => CareRepository(_db);

  Future<List<Plant>> getAll() async {
    final rows = await _db.query('plants', orderBy: 'id ASC');
    return List<Plant>.unmodifiable(rows.map(Plant.fromMap));
  }

  /// A valid ID can refer to a plant that no longer exists.
  Future<Plant?> getById(int id) async {
    requirePositive(id, 'id');
    final rows = await _db.query('plants', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Plant.fromMap(rows.single);
  }

  /// Only new plants can be inserted. SQLite supplies the persistent ID.
  Future<int> insert(Plant plant) async {
    if (plant.id != null) {
      throw ArgumentError.value(plant.id, 'id', 'Expected a new plant');
    }
    return _db.insert('plants', plant.toMap());
  }

  Future<void> update(Plant plant) =>
      _updateFields(plant.id, plant.toMap()..remove('id'));

  Future<void> updateDetails(Plant plant) => _updateFields(plant.id, {
    'name': plant.name,
    'room': plant.room,
    'species': plant.species,
    if (plant.photoPath != null) 'photo_path': plant.photoPath,
    'watering_interval_days': plant.wateringIntervalDays,
    'reminder_enabled': plant.reminderEnabled ? 1 : 0,
  });

  Future<void> _updateFields(int? id, Map<String, Object?> values) async {
    if (id == null) {
      throw ArgumentError('Updating a plant requires its ID');
    }
    final count = await _db.update(
      'plants',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count != 1) {
      throw StateError('Plant $id does not exist');
    }
  }

  Future<void> updateNote(int id, String note) async {
    final text = note.trim();
    if (text.isEmpty) throw ArgumentError('A note must contain text');
    await _updateFields(id, {'note': text});
  }

  /// Keep a write and the subsequent list read in the same SQLite transaction.
  Future<T> transaction<T>(Future<T> Function(PlantRepository) action) {
    final db = _db;
    if (db is Transaction) return action(this);
    return db.database.transaction((txn) => action(PlantRepository(txn)));
  }
}
