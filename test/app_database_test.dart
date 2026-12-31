import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planty/data/app_database.dart';
import 'package:planty/data/light_repository.dart';
import 'package:planty/data/garden_state.dart';
import 'package:planty/data/plant_repository.dart';
import 'package:planty/data/settings_repository.dart';
import 'package:planty/models/app_settings.dart';
import 'package:planty/models/care_task.dart';
import 'package:planty/models/light_reading.dart';
import 'package:planty/models/plant.dart';
import 'package:planty/services/session_service.dart';
import 'package:planty/services/notification_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final instant = DateTime.parse('2026-12-18T00:15:12.123456+02:00');

Plant plant({String name = 'Fern', int interval = 3}) => Plant(
  name: name,
  room: 'Kitchen',
  species: 'Nephrolepis',
  wateringIntervalDays: interval,
  reminderEnabled: true,
  createdAt: instant.toLocal(),
);

CareTask task(int plantId) => CareTask(
  plantId: plantId,
  type: CareTaskType.watering,
  scheduledAt: instant,
);

LightReading reading(int plantId, {double lux = 1200.5}) =>
    LightReading(plantId: plantId, lux: lux, timestamp: instant);

void main() {
  sqfliteFfiInit();

  test(
    'Models reject invalid identities, intervals, labels and measurements',
    () {
      for (final value in [-1, 0]) {
        expect(() => plant(interval: value), throwsArgumentError);
        expect(() => task(value), throwsArgumentError);
        expect(() => reading(value), throwsArgumentError);
        expect(
          () => Plant.fromMap({...plant().toMap(), 'id': value}),
          throwsArgumentError,
        );
      }
      for (final field in ['name', 'room', 'species']) {
        expect(
          () => Plant.fromMap({...plant().toMap(), field: '  \t'}),
          throwsArgumentError,
        );
      }
      for (final lux in [-1.0, double.nan, double.infinity]) {
        expect(() => reading(1, lux: lux), throwsArgumentError);
      }
      expect(
        () => AppSettings.fromMap({
          ...const AppSettings().toMap(),
          'dark_mode': 2,
        }),
        throwsFormatException,
      );
    },
  );

  group('SQLite schema', () {
    late Database db;
    late Directory directory;
    Future<Database> open() => AppDatabase.open(
      factory: databaseFactoryFfi,
      path: File.fromUri(directory.uri.resolve('planty.db')).path,
    );

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('planty_');
      addTearDown(() => directory.delete(recursive: true));
      db = await open();
      addTearDown(() => db.close());
    });

    test(
      'Watering alarms follow committed Diary and preference changes',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        const channel = MethodChannel(
          'dexterous.com/flutter/local_notifications',
        );
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        final alarms = <int, Map>{};
        var allowed = false;
        var scheduled = 0;
        messenger.setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'initialize':
            case 'canScheduleExactNotifications':
              return true;
            case 'areNotificationsEnabled':
            case 'requestNotificationsPermission':
              return allowed;
            case 'pendingNotificationRequests':
              return alarms.values.toList();
            case 'zonedSchedule':
              alarms[call.arguments['id']] = call.arguments as Map;
              scheduled++;
            case 'cancel':
              alarms.remove(call.arguments['id']);
          }
          return null;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        final id = await db.insert('plants', plant().toMap());
        final garden = GardenState(
          PlantRepository(db),
          syncNotifications: ({requestPermission = false}) =>
              NotificationService.instance.sync(
                db,
                requestPermission: requestPermission,
              ),
        );
        addTearDown(garden.dispose);
        final at = DateTime.now().add(const Duration(days: 1));
        final reminder = CareTask(
          plantId: id,
          type: CareTaskType.watering,
          scheduledAt: at,
        );
        final taskId = await garden.saveReminder(reminder);
        expect(garden.careTasks.single.id, taskId);
        expect(alarms, isEmpty);
        allowed = true;
        await garden.load();
        await garden.load();
        expect(scheduled, 1);
        final originalTime = alarms[taskId]!['scheduledDateTime'];
        await garden.rescheduleReminder(
          taskId,
          at.add(const Duration(hours: 1)),
        );
        expect(alarms.keys, [taskId]);
        expect(alarms[taskId]!['scheduledDateTime'], isNot(originalTime));
        final settings = SettingsRepository(db);
        await settings.updatePreferences(wateringReminders: false);
        expect(alarms, isEmpty);
        await settings.updatePreferences(wateringReminders: true);
        expect(alarms.keys, [taskId]);
        await garden.completeTask(taskId);
        expect(alarms, isEmpty);
        final next = await garden.saveReminder(reminder);
        expect(alarms.keys, [next]);
        await garden.cancelReminder(next);
        expect(alarms, isEmpty);
      },
    );

    test('Demo session survives restart and logout preserves preferences and plants', () async {
      final plantId = await db.insert('plants', plant().toMap());
      var session = await SessionService.load(SettingsRepository(db));
      expect(session.settings.loggedIn, isFalse);
      expect(
        await session.login(SessionService.demoUsername, 'wrong'),
        isFalse,
      );
      expect(session.settings.loggedIn, isFalse);
      final changes = <AppSettings>[];
      session.addListener(() => changes.add(session.settings));
      expect(
        await session.login(
          SessionService.demoUsername,
          SessionService.demoPassword,
        ),
        isTrue,
      );
      await session.updatePreferences(
        wateringReminders: false,
        weatherAlerts: true,
      );
      await session.updatePreferences(dailyCareSummary: true);
      expect(changes.first.loggedIn, isTrue);
      expect(changes.last.dailyCareSummary, isTrue);
      session.dispose();
      await db.close();
      db = await open();
      final repository = SettingsRepository(db);
      session = await SessionService.load(repository);
      addTearDown(session.dispose);
      final preferences = const AppSettings(
        wateringReminders: false,
        weatherAlerts: true,
        dailyCareSummary: true,
      ).toMap();
      expect(session.settings.toMap(), {...preferences, 'logged_in': 1});
      await session.logout();
      expect((await repository.load()).toMap(), preferences);
      expect(session.settings.loggedIn, isFalse);
      expect((await db.query('plants')).single['id'], plantId);
    });

    test(
      'All four tables round-trip after closing and reopening the file',
      () async {
        final values = {
          ...plant().toMap(),
          'photo_path': 'fern.jpg',
          'note': 'By the window',
        };
        final plantId = await db.insert('plants', values);
        final completed = CareTask(
          plantId: plantId,
          type: CareTaskType.soilCheck,
          scheduledAt: instant,
          completedAt: instant.add(const Duration(minutes: 5)),
        );
        final taskId = await db.insert('care_tasks', completed.toMap());
        final light = reading(plantId);
        final lights = LightRepository(db);
        final otherId = await db.insert('plants', plant(name: 'Ivy').toMap());
        await lights.saveSample(otherId, [0]);
        expect(await lights.saveSample(plantId, []), isNull);
        final readingId = await lights.saveSample(plantId, [
          0,
          light.lux,
          light.lux * 3,
        ], timestamp: light.timestamp);
        const settings = AppSettings(
          wateringReminders: false,
          weatherAlerts: true,
          darkMode: true,
          loggedIn: true,
        );
        await db.insert('settings', settings.toMap());
        await db.close();
        db = await open();

        expect(await db.getVersion(), 1);
        final saved = Plant.fromMap(
          (await db.query(
            'plants',
            where: 'id = ?',
            whereArgs: [plantId],
          )).single,
        );
        expect(saved.toMap(), {...values, 'id': plantId});
        expect(
          saved.createdAt,
          DateTime.utc(2026, 12, 17, 22, 15, 12, 123, 456),
        );
        final savedTask = CareTask.fromMap(
          (await db.query('care_tasks')).single,
        );
        expect(savedTask.toMap(), {...completed.toMap(), 'id': taskId});
        final savedLight = (await LightRepository(db).history(plantId)).single;
        expect(savedLight.toMap(), {...light.toMap(), 'id': readingId});
        expect(
          AppSettings.fromMap((await db.query('settings')).single).toMap(),
          settings.toMap(),
        );
      },
    );

    test(
      'SQLite rejects invalid rows and duplicate IDs independently of models',
      () async {
        final invalid = throwsA(isA<DatabaseException>());
        final values = plant().toMap();
        final id = await db.insert('plants', values);
        for (final change in [
          {'id': id},
          {'name': ' '},
          {'name': ' \t'},
          {'room': '\n'},
          {'species': '\u00a0'},
          {'watering_interval_days': 0},
          {'watering_interval_days': -1},
          {'watering_interval_days': 1.5},
          {'reminder_enabled': 2},
          {'created_at': 'invalid'},
        ]) {
          await expectLater(
            db.insert('plants', {...values, ...change}),
            invalid,
          );
        }
        await expectLater(
          db.insert('care_tasks', {...task(id).toMap(), 'type': 'unknown'}),
          invalid,
        );
        await expectLater(
          db.insert('light_readings', {...reading(id).toMap(), 'lux': -1}),
          invalid,
        );
        final settings = const AppSettings().toMap();
        await expectLater(
          db.insert('settings', {...settings, 'dark_mode': 2}),
          invalid,
        );
        await db.insert('settings', settings);
        await expectLater(
          db.insert('settings', {...settings, 'id': 2}),
          invalid,
        );
        expect(await db.query('plants'), hasLength(1));
      },
    );

    test(
      'Foreign keys survive reopen and cascade only for the deleted plant',
      () async {
        final first = await db.insert('plants', plant().toMap());
        final second = await db.insert('plants', plant(name: 'Ivy').toMap());
        expect(first, isNot(second));
        for (final id in [first, second]) {
          await db.insert('care_tasks', task(id).toMap());
          await db.insert('light_readings', reading(id, lux: 0).toMap());
        }
        await db.close();
        db = await open();
        await db.delete('plants', where: 'id = ?', whereArgs: [first]);
        final invalid = throwsA(isA<DatabaseException>());
        await expectLater(
          db.insert('care_tasks', task(first).toMap()),
          invalid,
        );
        await expectLater(
          db.insert('light_readings', reading(first).toMap()),
          invalid,
        );
        final pending = CareTask.fromMap((await db.query('care_tasks')).single);
        expect(pending.plantId, second);
        expect(pending.completedAt, isNull);
        final retained = LightReading.fromMap(
          (await db.query('light_readings')).single,
        );
        expect(retained.plantId, second);
        expect(retained.lux, 0);
        expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      },
    );
  });
}
