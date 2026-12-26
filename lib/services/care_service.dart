import '../data/plant_repository.dart';
import '../models/care_task.dart';
import '../models/plant.dart';

class WateringSchedule {
  const WateringSchedule({
    required this.lastWatering,
    required this.nextWatering,
    this.wateredToday = false,
  });

  final DateTime? lastWatering;
  final DateTime nextWatering;
  final bool wateredToday;

  bool needsWater(DateTime now) => !_day(nextWatering).isAfter(_day(now));
}

DateTime _day(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day);
}

class CareService {
  CareService({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  DateTime get now => _clock();

  bool needsWater(Plant plant, Iterable<CareTask> tasks) =>
      wateringFor(plant, tasks).needsWater(_clock());

  WateringSchedule wateringFor(Plant plant, Iterable<CareTask> tasks) {
    DateTime? last;
    for (final task in tasks) {
      final at = task.completedAt;
      if (task.plantId == plant.id &&
          task.type == CareTaskType.watering &&
          at != null &&
          (last == null || at.isAfter(last))) {
        last = at;
      }
    }
    if (last == null) {
      return WateringSchedule(
        lastWatering: null,
        nextWatering: plant.createdAt,
      );
    }
    // Use calendar days so a daylight-saving transition preserves local time.
    final local = last.toLocal();
    final next = DateTime(
      local.year,
      local.month,
      local.day + plant.wateringIntervalDays,
      local.hour,
      local.minute,
      local.second,
      local.millisecond,
      local.microsecond,
    );
    return WateringSchedule(
      lastWatering: last,
      nextWatering: next.toUtc(),
      wateredToday: _day(last) == _day(_clock()),
    );
  }

  /// Only the automatic occurrence has no stored task ID. A watering reminder
  /// on its due day already represents that occurrence in the calendar.
  List<CareTask> pendingTasks(List<Plant> plants, List<CareTask> tasks) {
    final byPlant = <int, List<CareTask>>{};
    final pending = <CareTask>[];
    for (final task in tasks) {
      (byPlant[task.plantId] ??= []).add(task);
      if (task.completedAt == null) pending.add(task);
    }
    for (final plant in plants) {
      final id = plant.id!;
      final records = byPlant[id] ?? const <CareTask>[];
      final next = wateringFor(plant, records).nextWatering;
      final dueDay = _day(next);
      if (!records.any(
        (task) =>
            task.type == CareTaskType.watering &&
            task.completedAt == null &&
            _day(task.scheduledAt) == dueDay,
      )) {
        pending.add(
          CareTask(plantId: id, type: CareTaskType.watering, scheduledAt: next),
        );
      }
    }
    pending.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return List.unmodifiable(pending);
  }

  Future<int> saveReminder(PlantRepository repo, CareTask task) {
    if (task.completedAt != null) {
      throw ArgumentError('A reminder must be pending');
    }
    return repo.care.save(task);
  }

  Future<bool> completeTask(PlantRepository repo, int taskId) =>
      repo.care.complete(taskId, _clock());

  /// Details and a derived calendar occurrence use this same atomic operation.
  Future<bool> waterPlant(
    PlantRepository repository,
    int plantId, {
    DateTime? occurrence,
  }) => repository.transaction((repo) async {
    final plant = await repo.getById(plantId);
    if (plant == null) throw StateError('Plant $plantId does not exist');
    final tasks = await repo.care.list(plantId: plantId);
    final schedule = wateringFor(plant, tasks);
    final now = _clock();
    final today = _day(now);
    final last = schedule.lastWatering;
    if (last != null && _day(last) == today) return false;
    if (occurrence != null && occurrence != schedule.nextWatering) return false;

    for (final task in tasks) {
      if (task.type != CareTaskType.watering || task.completedAt != null) {
        continue;
      }
      if (occurrence != null) {
        // A reminder may have replaced the displayed automatic occurrence.
        if (_day(task.scheduledAt) == _day(occurrence)) return false;
      } else if (!_day(task.scheduledAt).isAfter(today)) {
        return repo.care.complete(task.id!, now);
      }
    }
    await repo.care.save(
      CareTask(
        plantId: plantId,
        type: CareTaskType.watering,
        scheduledAt:
            occurrence ??
            (schedule.nextWatering.isAfter(now) ? now : schedule.nextWatering),
        completedAt: now,
      ),
    );
    return true;
  });
}
