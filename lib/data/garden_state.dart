import 'package:flutter/foundation.dart';

import '../models/care_task.dart';
import '../models/plant.dart';
import '../services/care_service.dart';
import 'plant_repository.dart';

class GardenState extends ChangeNotifier {
  GardenState(this._repository, {CareService? careService})
    : _care = careService ?? CareService();

  final PlantRepository _repository;
  final CareService _care;
  List<Plant> _plants = const [];
  List<CareTask> _tasks = const [];
  bool _disposed = false;

  List<Plant> get plants => _plants;
  List<CareTask> get careTasks => _tasks;
  List<CareTask> get pendingTasks => _care.pendingTasks(_plants, _tasks);
  WateringSchedule wateringFor(Plant plant) => _care.wateringFor(plant, _tasks);
  bool needsWater(Plant plant) => _care.needsWater(plant, _tasks);

  Future<void> load() async {
    final snapshot = await _repository.transaction(_read);
    _publish(snapshot);
  }

  Future<int> insert(Plant plant) => _write((repo) => repo.insert(plant));

  Future<void> update(Plant plant) => _write((repo) => repo.update(plant));

  Future<void> updateDetails(Plant plant) =>
      _write((repo) => repo.updateDetails(plant));

  Future<void> updateNote(int plantId, String note) =>
      _write((repo) => repo.updateNote(plantId, note));

  Future<int> saveReminder(CareTask task) =>
      _write((repo) => _care.saveReminder(repo, task));

  Future<bool> waterPlant(int plantId) =>
      _write((repo) => _care.waterPlant(repo, plantId));

  Future<bool> completeTask(int taskId) =>
      _write((repo) => _care.completeTask(repo, taskId));

  Future<(List<Plant>, List<CareTask>)> _read(PlantRepository repo) async =>
      (await repo.getAll(), await repo.care.list());

  Future<T> _write<T>(Future<T> Function(PlantRepository) write) async {
    final (result, snapshot) = await _repository.transaction((repo) async {
      final result = await write(repo);
      return (result, await _read(repo));
    });
    _publish(snapshot);
    return result;
  }

  void _publish((List<Plant>, List<CareTask>) snapshot) {
    if (_disposed) return;
    final (plants, tasks) = snapshot;
    _plants = plants;
    _tasks = tasks;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
