import 'package:sqflite/sqflite.dart';

import '../models/care_task.dart';
import '../models/model_values.dart';

class CareRepository {
  CareRepository(this._db);

  final DatabaseExecutor _db;

  Future<int> save(CareTask task) async {
    if (task.id != null) {
      throw ArgumentError.value(task.id, 'id', 'Expected a new care task');
    }
    return _db.insert('care_tasks', task.toMap());
  }

  Future<List<CareTask>> list({int? plantId}) async {
    requirePositive(plantId, 'plantId');
    final rows = await _db.query(
      'care_tasks',
      where: plantId == null ? null : 'plant_id = ?',
      whereArgs: plantId == null ? null : [plantId],
      orderBy: 'scheduled_at, id',
    );
    return List.unmodifiable(rows.map(CareTask.fromMap));
  }

  Future<bool> reschedule(int taskId, DateTime at) async =>
      await _db.update(
        'care_tasks',
        {'scheduled_at': at.microsecondsSinceEpoch},
        where: 'id = ? AND completed_at IS NULL',
        whereArgs: [taskId],
      ) ==
      1;

  Future<bool> cancel(int taskId) async =>
      await _db.delete(
        'care_tasks',
        where: 'id = ? AND completed_at IS NULL',
        whereArgs: [taskId],
      ) ==
      1;

  /// A repeated completion keeps the timestamp of the first successful tap.
  Future<bool> complete(int taskId, DateTime at) async {
    requirePositive(taskId, 'taskId');
    final changed = await _db.update(
      'care_tasks',
      {'completed_at': at.microsecondsSinceEpoch},
      where: 'id = ? AND completed_at IS NULL',
      whereArgs: [taskId],
    );
    return changed == 1;
  }
}
