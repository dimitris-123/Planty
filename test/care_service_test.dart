import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:planty/data/app_database.dart';
import 'package:planty/data/garden_state.dart';
import 'package:planty/data/plant_repository.dart';
import 'package:planty/models/care_task.dart';
import 'package:planty/models/plant.dart';
import 'package:planty/services/care_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  final created = DateTime(2026, 12, 19, 16, 30);
  late DateTime now;
  late Directory directory;
  late Database db;
  late GardenState garden;
  late int plantId;

  Plant plant({int? id, int interval = 3}) => Plant(
    id: id,
    name: 'Fern',
    room: 'Bedroom',
    species: 'Nephrolepis',
    wateringIntervalDays: interval,
    reminderEnabled: true,
    createdAt: created,
  );

  Future<void> open() async {
    db = await AppDatabase.open(
      factory: databaseFactoryFfi,
      path: File.fromUri(directory.uri.resolve('planty.db')).path,
    );
    garden = GardenState(
      PlantRepository(db),
      careService: CareService(clock: () => now),
    );
    await garden.load();
  }

  setUp(() async {
    now = created;
    directory = await Directory.systemTemp.createTemp('planty_care_');
    await open();
    addTearDown(() async {
      garden.dispose();
      await db.close();
      await directory.delete(recursive: true);
    });
    plantId = await garden.insert(plant());
  });

  test('An automatic calendar checkbox cannot complete a different reminder or a stale occurrence', () async {
    final occurrence = garden.pendingTasks.single.scheduledAt;
    final earlier = await garden.saveReminder(
      CareTask(
        plantId: plantId,
        type: CareTaskType.watering,
        scheduledAt: DateTime(2026, 12, 18),
      ),
    );
    expect(await garden.waterPlant(plantId, occurrence: occurrence), isTrue);
    expect(
      garden.careTasks.singleWhere((t) => t.id == earlier).completedAt,
      isNull,
    );
    now = DateTime(2026, 12, 20);
    expect(await garden.waterPlant(plantId, occurrence: occurrence), isFalse);
    expect(garden.careTasks.where((t) => t.completedAt != null), hasLength(1));
  });

  test('First watering, local day rollover, overdue and an interval edit survive restart', () async {
    final fern = garden.plants.single;
    expect(garden.wateringFor(fern).lastWatering, isNull);
    expect(garden.pendingTasks.single.scheduledAt, created.toUtc());
    expect(garden.needsWater(fern), isTrue);
    final writes = await Future.wait([
      garden.waterPlant(plantId),
      garden.waterPlant(plantId),
    ]);
    expect(writes, unorderedEquals([true, false]));
    final first = garden.careTasks.single;
    expect(first.completedAt, created.toUtc());
    expect(garden.wateringFor(fern).lastWatering, first.completedAt);
    expect(
      garden.pendingTasks.single.scheduledAt,
      DateTime(2026, 12, 22, 16, 30).toUtc(),
    );
    now = DateTime(2026, 12, 21, 23, 59);
    expect(garden.needsWater(fern), isFalse);
    now = DateTime(2026, 12, 22);
    expect(garden.needsWater(fern), isTrue);
    now = DateTime(2026, 12, 24);
    expect(garden.needsWater(fern), isTrue);
    await garden.update(plant(id: plantId, interval: 7));
    expect(garden.needsWater(garden.plants.single), isFalse);
    garden.dispose();
    await db.close();
    await open();
    expect(garden.careTasks.single.toMap(), first.toMap());
    expect(
      garden.wateringFor(garden.plants.single).lastWatering,
      created.toUtc(),
    );
    expect(
      garden.pendingTasks.single.scheduledAt,
      DateTime(2026, 12, 26, 16, 30).toUtc(),
    );
  });

  test(
    'Details and Diary share watering while other reminders keep their dates',
    () async {
      final otherId = await garden.insert(plant());
      Future<int> remind(int id, CareTaskType type, DateTime due) => garden
          .saveReminder(CareTask(plantId: id, type: type, scheduledAt: due));
      final tomorrow = DateTime(2026, 12, 20, 9);
      final future = await remind(plantId, CareTaskType.watering, tomorrow);
      final soil = await remind(plantId, CareTaskType.soilCheck, now);
      final today = await remind(plantId, CareTaskType.watering, now);
      final other = await remind(otherId, CareTaskType.watering, now);
      expect(
        garden.pendingTasks.map((task) => task.id),
        unorderedEquals([today, future, soil, other]),
      );
      final latest = <CareTask>[];
      garden.addListener(
        () => latest
          ..clear()
          ..addAll(garden.careTasks),
      );

      await Future.wait([
        garden.waterPlant(plantId),
        garden.completeTask(today),
      ]);
      expect(latest.where((task) => task.completedAt != null).single.id, today);
      expect(await garden.completeTask(soil), isTrue);
      expect(await garden.completeTask(soil), isFalse);
      expect(await garden.completeTask(other), isTrue);
      expect(await garden.waterPlant(otherId), isFalse);
      expect(garden.careTasks, hasLength(4));
      await garden.update(plant(id: plantId, interval: 5));
      final pending = garden.pendingTasks.where(
        (task) => task.plantId == plantId,
      );
      expect(pending.map((task) => task.scheduledAt), [
        tomorrow.toUtc(),
        DateTime(2026, 12, 24, 16, 30).toUtc(),
      ]);
      expect(pending.first.id, future);
      expect(pending.last.id, isNull);
      now = tomorrow;
      expect(await garden.completeTask(future), isTrue);
      expect(await garden.waterPlant(plantId), isFalse);
      expect(
        garden.wateringFor(garden.plants.first).lastWatering,
        tomorrow.toUtc(),
      );
      expect(
        garden.pendingTasks
            .where((task) => task.plantId == plantId)
            .single
            .scheduledAt,
        DateTime(2026, 12, 25, 9).toUtc(),
      );
    },
  );
}
