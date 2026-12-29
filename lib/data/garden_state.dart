import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/care_task.dart';
import '../models/plant.dart';
import '../services/care_service.dart';
import '../services/progress_service.dart';
import 'plant_repository.dart';

class GardenState extends ChangeNotifier {
  GardenState(
    this._repository, {
    CareService? careService,
    this.syncNotifications,
  }) : _care = careService ?? CareService();

  final PlantRepository _repository;
  final CareService _care;
  final Future<void> Function({bool requestPermission})? syncNotifications;
  List<Plant> _plants = const [];
  List<CareTask> _tasks = const [];
  bool _disposed = false;
  Timer? _midnight;

  List<Plant> get plants => _plants;
  List<CareTask> get careTasks => _tasks;
  List<CareTask> get pendingTasks => _care.pendingTasks(_plants, _tasks);
  Iterable<CareTask> get calendarTasks => [
    ..._tasks.where((task) => task.completedAt != null),
    ...pendingTasks,
  ];
  DateTime get now => _care.now;
  CareProgress get progress => ProgressService.calculate(calendarTasks, now);
  WateringSchedule wateringFor(Plant plant) => _care.wateringFor(plant, _tasks);
  bool needsWater(Plant plant) => _care.needsWater(plant, _tasks);

  Future<void> load() async {
    final snapshot = await _repository.transaction(_read);
    _publish(snapshot);
    if (!_disposed) _scheduleDayChange();
    if (!_disposed) await syncNotifications?.call(requestPermission: true);
  }

  void _scheduleDayChange() {
    _midnight?.cancel();
    final local = now.toLocal();
    final tomorrow = DateTime(local.year, local.month, local.day + 1);
    _midnight = Timer(tomorrow.difference(local), () {
      _scheduleDayChange();
      notifyListeners();
    });
  }

  Future<int> insert(Plant plant) => _write((repo) => repo.insert(plant));

  Future<void> update(Plant plant) => _write((repo) => repo.update(plant));

  Future<void> updateDetails(Plant plant) =>
      _write((repo) => repo.updateDetails(plant));

  Future<void> updateNote(int plantId, String note) =>
      _write((repo) => repo.updateNote(plantId, note));

  Future<int> saveReminder(CareTask task) => _write(
    (repo) => _care.saveReminder(repo, task),
    requestPermission: task.type == CareTaskType.watering,
  );

  Future<bool> rescheduleReminder(int taskId, DateTime at) => _write(
    (repo) => repo.care.reschedule(taskId, at),
    requestPermission: true,
  );

  Future<bool> cancelReminder(int taskId) =>
      _write((repo) => repo.care.cancel(taskId));

  Future<bool> waterPlant(int plantId, {DateTime? occurrence}) =>
      _write((repo) => _care.waterPlant(repo, plantId, occurrence: occurrence));

  Future<bool> completeTask(int taskId) =>
      _write((repo) => _care.completeTask(repo, taskId));

  Future<(List<Plant>, List<CareTask>)> _read(PlantRepository repo) async =>
      (await repo.getAll(), await repo.care.list());

  Future<T> _write<T>(
    Future<T> Function(PlantRepository) write, {
    bool requestPermission = false,
  }) async {
    final (result, snapshot) = await _repository.transaction((repo) async {
      final result = await write(repo);
      return (result, await _read(repo));
    });
    _publish(snapshot);
    if (!_disposed) {
      await syncNotifications?.call(requestPermission: requestPermission);
    }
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
    _midnight?.cancel();
    super.dispose();
  }
}
