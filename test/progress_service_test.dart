import 'package:flutter_test/flutter_test.dart';
import 'package:planty/data/app_database.dart';
import 'package:planty/data/garden_state.dart';
import 'package:planty/data/plant_repository.dart';
import 'package:planty/models/care_task.dart';
import 'package:planty/models/plant.dart';
import 'package:planty/services/care_service.dart';
import 'package:planty/services/progress_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test(
    'Streak counts distinct local dates; the scheduled week starts on Monday',
    () {
      final tasks = <CareTask>[];
      CareProgress on(int day) =>
          ProgressService.calculate(tasks, DateTime(2026, 12, day, 23, 59));
      void add(int scheduled, [int? completed]) => tasks.add(
        CareTask(
          plantId: 1,
          type: CareTaskType.healthCheck,
          scheduledAt: DateTime(2026, 12, scheduled),
          completedAt: completed == null
              ? null
              : DateTime(2026, 12, completed, 0, 1),
        ),
      );
      expect(on(20).fraction, 0);
      add(19, 19);
      add(20, 20);
      add(20, 20);
      add(21);
      expect((on(20).streak, on(20).completed, on(20).total), (2, 3, 3));
      expect((on(21).streak, on(21).completed, on(21).total), (2, 0, 1));
      expect(on(22).streak, 0);
      add(22, 22);
      expect((on(22).streak, on(22).fraction), (1, .5));
    },
  );

  test(
    'Garden publishes progress after watering and completing a reminder',
    () async {
      sqfliteFfiInit();
      final db = await AppDatabase.open(
        path: inMemoryDatabasePath,
        factory: databaseFactoryFfi,
      );
      addTearDown(db.close);
      final monday = DateTime(2026, 12, 21, 12);
      final garden = GardenState(
        PlantRepository(db),
        careService: CareService(clock: () => monday),
      );
      addTearDown(garden.dispose);
      final id = await garden.insert(
        Plant(
          name: 'Fern',
          room: 'Office',
          species: 'Pteris',
          wateringIntervalDays: 7,
          reminderEnabled: true,
          createdAt: monday,
        ),
      );
      final reminder = await garden.saveReminder(
        CareTask(
          plantId: id,
          type: CareTaskType.soilCheck,
          scheduledAt: monday,
        ),
      );
      final changes = <(int, int, int)>[];
      garden.addListener(() {
        final p = garden.progress;
        changes.add((p.streak, p.completed, p.total));
      });
      await garden.waterPlant(id);
      await garden.completeTask(reminder);
      expect(changes, [(1, 1, 2), (1, 2, 2)]);
    },
  );
}
