import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/data/app_database.dart';
import 'package:planty/data/light_repository.dart';
import 'package:planty/data/plant_repository.dart';
import 'package:planty/data/settings_repository.dart';
import 'package:planty/services/session_service.dart';
import 'package:planty/main.dart';
import 'package:planty/models/plant.dart';
import 'package:planty/models/care_task.dart';
import 'package:planty/screens/app_shell.dart';
import 'package:planty/screens/my_garden_screen.dart';
import 'package:planty/screens/plant_details_screen.dart';
import 'package:planty/widgets/app_navigation.dart';
import 'package:planty/widgets/garden_cards.dart';
import 'package:planty/widgets/plant_cards.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Plant plant(String name, {int? id, String room = 'Kitchen'}) => Plant(
  id: id,
  name: name,
  room: room,
  species: 'Nephrolepis',
  wateringIntervalDays: 3,
  reminderEnabled: true,
  createdAt: DateTime.utc(2020, 12, 21),
);

class _NoLocationPermission extends GeolocatorPlatform {
  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.denied;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Directory directory;
  late Database db;

  Future<Database> open() => AppDatabase.open(
    factory: databaseFactoryFfiNoIsolate,
    path: File.fromUri(directory.uri.resolve('planty.db')).path,
  );

  setUp(() async {
    final location = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = _NoLocationPermission();
    addTearDown(() => GeolocatorPlatform.instance = location);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async => call.method == 'initialize' ? false : null,
        );
    directory = await Directory.systemTemp.createTemp('planty_shell_');
    addTearDown(() => directory.delete(recursive: true));
    db = await open();
    await SettingsRepository(db).setLoggedIn(true);
    addTearDown(() async {
      if (db.isOpen) await db.close();
    });
  });

  Future<void> start(WidgetTester tester, {double width = 412}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 917);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(MainApp(openDatabase: () async => db));
    await tester.pumpAndSettle();
  }

  testWidgets('Home opens empty and a single shell owns all three tabs', (
    tester,
  ) async {
    await start(tester);
    final garden = tester
        .widget<MyGardenScreen>(find.byType(MyGardenScreen))
        .garden;
    expect(find.text('No plants yet'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('0/0 tasks'), findsOneWidget);
    expect(find.text('0 plants need water'), findsOneWidget);
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.text('Search plants...'), findsOneWidget);
    expect(find.text('No plants yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('See all'), findsOneWidget);
    expect(find.byType(VerticalPlantCard), findsNothing);
    expect(find.byType(WaterTodayRow), findsNothing);
    expect(find.byType(GardenStatCard), findsNWidgets(2));

    void expectTab(int index) {
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(Navigator), findsOneWidget);
      final bar = tester.widget<PlantyBottomNavigationBar>(
        find.byType(PlantyBottomNavigationBar),
      );
      expect(bar.selectedIndex, index);
      expect(Navigator.canPop(tester.element(find.byType(AppShell))), isFalse);
    }

    expectTab(0);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expectTab(1);
    expect(find.textContaining('Plant Lighting'), findsOneWidget);
    expect(find.text('Add a plant to measure light.'), findsOneWidget);
    await tester.tap(find.text('Diary'));
    await tester.pumpAndSettle();
    expectTab(2);
    expect(find.textContaining('Smart Watering'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expectTab(0);
    expect(
      tester.widget<MyGardenScreen>(find.byType(MyGardenScreen)).garden,
      same(garden),
    );
  });

  testWidgets(
    'Light shows only the selected plant history after reopening SQLite',
    (tester) async {
      final plants = PlantRepository(db);
      final fern = await plants.insert(plant('Fern'));
      final ivy = await plants.insert(plant('Ivy'));
      await LightRepository(db).saveSample(fern, [108]);
      await LightRepository(db).saveSample(ivy, [722]);
      await tester.runAsync(() async {
        await db.close();
        db = await open();
      });
      await start(tester);
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      for (final (name, value, other) in [
        ('Fern', '108 lx', '722 lx'),
        ('Ivy', '722 lx', '108 lx'),
      ]) {
        await tester.tap(find.byType(DropdownButton<int>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(name).last);
        await tester.pumpAndSettle();
        expect(find.text('Light sensor unavailable'), findsOneWidget);
        expect(find.text(value), findsOneWidget);
        expect(find.text(other), findsNothing);
      }
      expect(await LightRepository(db).history(fern), hasLength(1));
      expect(await LightRepository(db).history(ivy), hasLength(1));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'My Plants combines the name search, room filters and name order',
    (tester) async {
      final repo = PlantRepository(db);
      await repo.insert(plant('Silver fern', room: 'Living Room'));
      await repo.insert(plant('Boston fern', room: 'Bedroom'));
      await repo.insert(plant('Basil', room: 'Living Room'));
      await repo.insert(plant('Kitchen fern'));
      await start(tester);
      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();

      List<String> names() => tester
          .widgetList<GridPlantCard>(find.byType(GridPlantCard))
          .map((card) => card.name)
          .toList();
      await tester.enterText(find.byType(EditableText), 'FeRn');
      await tester.pumpAndSettle();
      expect(names(), ['Boston fern', 'Kitchen fern', 'Silver fern']);
      await tester.tap(find.text('Living Room'));
      await tester.pumpAndSettle();
      expect(names(), ['Silver fern']);
      await tester.tap(find.text('Bedroom'));
      await tester.pumpAndSettle();
      expect(names(), ['Boston fern', 'Silver fern']);
      await tester.tap(find.byTooltip('Sort by name Z to A'));
      await tester.pumpAndSettle();
      expect(names(), ['Silver fern', 'Boston fern']);
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(names(), ['Silver fern', 'Kitchen fern', 'Boston fern']);
      await tester.enterText(find.byType(EditableText), 'cactus');
      await tester.pumpAndSettle();
      expect(names(), isEmpty);
      expect(find.text('No matching plants'), findsOneWidget);
      await tester.tap(find.text('Diary'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Smart Watering'), findsOneWidget);
      expect(Navigator.canPop(tester.element(find.byType(AppShell))), isFalse);
    },
  );

  testWidgets('Add More opens one route and both back actions return to Home', (
    tester,
  ) async {
    await start(tester, width: 320);
    for (final systemBack in [false, true]) {
      await tester.ensureVisible(find.text('Add More'));
      await tester.tap(find.text('Add More'));
      await tester.pumpAndSettle();
      expect(find.text('Add a Plant'), findsOneWidget);
      expect(find.byType(PlantyBottomNavigationBar), findsNothing);
      if (systemBack) {
        await tester.binding.handlePopRoute();
      } else {
        await tester.tap(find.byTooltip('Back'));
      }
      await tester.pumpAndSettle();
      expect(find.text('My Plants'), findsOneWidget);
      expect(find.byType(AppShell), findsOneWidget);
      expect(
        tester
            .widget<PlantyBottomNavigationBar>(
              find.byType(PlantyBottomNavigationBar),
            )
            .selectedIndex,
        0,
      );
    }
    expect(await PlantRepository(db).getAll(), isEmpty);
  });

  testWidgets(
    'Stored plants survive navigation, live changes and reopening SQLite',
    (tester) async {
      final repo = PlantRepository(db);
      final fernId = await repo.insert(plant('Fern'));
      final ivyId = await repo.insert(plant('Ivy'));
      final original = (await repo.getById(ivyId))!.toMap();
      await start(tester);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Fern'), findsOneWidget);
      expect(find.text('Ivy'), findsOneWidget);
      final garden = tester
          .widget<MyGardenScreen>(find.byType(MyGardenScreen))
          .garden;
      await garden.insert(plant('Basil'));
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Basil'), findsOneWidget);
      await garden.update(plant('Boston fern', id: fernId));
      await tester.pumpAndSettle();
      expect(find.text('Fern'), findsNothing);
      expect(find.text('Boston fern'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.text('Add More'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Boston fern'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(db.isOpen, isFalse);
      await tester.runAsync(() async {
        db = await open();
        final reopened = PlantRepository(db);
        expect((await reopened.getById(ivyId))!.toMap(), original);
        expect((await reopened.getAll()).map((p) => p.name), [
          'Boston fern',
          'Ivy',
          'Basil',
        ]);
      });
    },
  );

  testWidgets(
    'Both card routes open the correct plant and persist a single watering',
    (tester) async {
      final repo = PlantRepository(db);
      final fern = await repo.insert(plant('Fern', room: 'Bedroom'));
      final ivy = await repo.insert(plant('Ivy'));
      await start(tester, width: 320);
      await tester.tap(find.byKey(ValueKey(ivy)));
      await tester.pumpAndSettle();
      expect(find.text('Kitchen • Nephrolepis'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'Fer');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Needs Water'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(fern)));
      await tester.pumpAndSettle();
      expect(find.text('Bedroom • Nephrolepis'), findsOneWidget);
      expect(find.textContaining('Never watered'), findsOneWidget);
      final water = find.text('I just watered');
      await tester.ensureVisible(water);
      await tester.tap(water);
      await tester.tap(water);
      await tester.pumpAndSettle();
      expect(find.text('Watered'), findsOneWidget);
      final task = (await repo.care.list()).single;
      expect(task.plantId, fern);
      expect(task.completedAt, isNotNull);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('No matching plants'), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'Fer',
      );
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('1 plant needs water'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        db = await open();
      });
      await start(tester);
      await tester.tap(find.byKey(ValueKey(fern)));
      await tester.pumpAndSettle();
      expect(find.text('Watered'), findsOneWidget);
      final format = MaterialLocalizations.of(
        tester.element(find.byType(PlantDetailsScreen)),
      ).formatShortDate;
      final last = task.completedAt!.toLocal();
      final next = DateTime(last.year, last.month, last.day + 3);
      expect(
        find.text(
          'Last watering: ${format(last)}\nNext watering: ${format(next)}',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Failed watering remains retryable and unknown IDs have no action',
    (tester) async {
      final repo = PlantRepository(db);
      final id = await repo.insert(plant('Fern'));
      await start(tester);
      final garden = tester
          .widget<MyGardenScreen>(find.byType(MyGardenScreen))
          .garden;
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => PlantDetailsScreen(garden: garden, plantId: id + 1),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Plant not found.'), findsOneWidget);
      expect(find.text('I just watered'), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await db.execute(
        "CREATE TRIGGER reject_water BEFORE INSERT ON care_tasks BEGIN SELECT RAISE(ABORT, 'test failure'); END",
      );
      await tester.tap(find.byKey(ValueKey(id)));
      await tester.pumpAndSettle();
      final feedback = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate' ||
                call.method == 'SystemSound.play') {
              feedback.add(call.method);
              if (call.method == 'HapticFeedback.vibrate') {
                throw PlatformException(code: 'unavailable');
              }
            }
            return null;
          });
      await tester.tap(find.text('I just watered'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not save watering'), findsOneWidget);
      expect(find.text('I just watered'), findsOneWidget);
      expect(await repo.care.list(), isEmpty);
      expect(feedback, isEmpty);
      await db.execute('DROP TRIGGER reject_water');
      await tester.tap(find.text('I just watered'));
      await tester.tap(find.text('I just watered'));
      await tester.pumpAndSettle();
      expect(find.text('Watered'), findsOneWidget);
      expect(feedback, ['HapticFeedback.vibrate', 'SystemSound.play']);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    },
  );

  testWidgets('Notes prefill, cancel and persist only for the selected plant', (
    tester,
  ) async {
    final repo = PlantRepository(db);
    final fern = await repo.insert(plant('Fern'));
    final ivy = await repo.insert(plant('Ivy'));
    await repo.updateNote(ivy, 'Keep in shade');
    final ivyBefore = (await repo.getById(ivy))!.toMap();
    await start(tester);
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    final addNote = find.text('+ Add Note');
    final input = find.byType(TextFormField);
    final save = find.text('Save');
    await tap(find.byKey(ValueKey(ivy)));
    await tap(addNote);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'Keep in shade',
    );
    await tester.enterText(input, 'Discard this');
    await tap(find.text('Cancel'));
    expect(find.text('Keep in shade'), findsOneWidget);
    await tap(find.byTooltip('Back'));
    await tap(find.byKey(ValueKey(fern)));
    await tap(addNote);
    await tester.enterText(input, '  ');
    await tap(save);
    expect(find.text('Enter a note.'), findsOneWidget);
    expect((await repo.getById(fern))!.note, isNull);
    await tester.enterText(input, '  Rotate weekly  ');
    await db.execute('PRAGMA query_only = ON');
    await tap(save);
    expect(find.textContaining('Could not save your note'), findsOneWidget);
    await db.execute('PRAGMA query_only = OFF');
    await tap(save);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Rotate weekly'), findsOneWidget);
    await tap(addNote);
    await tester.enterText(input, 'East window');
    await tap(save);
    expect(find.text('East window'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      db = await open();
    });
    await start(tester);
    await tap(find.byKey(ValueKey(fern)));
    expect(find.text('East window'), findsOneWidget);
    expect((await PlantRepository(db).getById(ivy))!.toMap(), ivyBefore);
  });

  testWidgets(
    'Diary dates select the right tasks and one checkbox persists across restart',
    (tester) async {
      final repo = PlantRepository(db);
      final fern = await repo.insert(plant('Fern'));
      final ivy = await repo.insert(plant('Ivy'));
      final today = DateTime.now();
      final other = DateTime(
        today.year,
        today.month,
        today.day + (today.weekday == 1 ? 1 : -1),
      );
      final water = await repo.care.save(
        CareTask(
          plantId: fern,
          type: CareTaskType.watering,
          scheduledAt: today,
        ),
      );
      await repo.care.save(
        CareTask(
          plantId: ivy,
          type: CareTaskType.healthCheck,
          scheduledAt: other,
        ),
      );
      await start(tester, width: 320);
      await tester.tap(find.text('Diary'));
      await tester.pumpAndSettle();
      expect(find.text('Weather unavailable'), findsOneWidget);
      expect(find.text('Athens, Greece (default)'), findsOneWidget);
      expect(find.text('Fern'), findsOneWidget);
      expect(find.text('Ivy'), findsNothing);
      await tester.tap(find.text('${other.day}'));
      await tester.pumpAndSettle();
      expect(find.text('Ivy'), findsOneWidget);
      expect(find.text('Health check'), findsOneWidget);
      await tester.tap(find.text('See more'));
      await tester.pumpAndSettle();
      final picker = find.byType(DatePickerDialog);
      if (other.month != today.month) {
        final labels = MaterialLocalizations.of(tester.element(picker));
        await tester.tap(
          find.byTooltip(
            other.isBefore(today)
                ? labels.nextMonthTooltip
                : labels.previousMonthTooltip,
          ),
        );
        await tester.pumpAndSettle();
      }
      await tester.tap(
        find.descendant(of: picker, matching: find.text('${today.day}')).last,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Fern'), findsOneWidget);
      final checkbox = find.byType(Checkbox);
      await tester.ensureVisible(checkbox);
      final feedback = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate' ||
                call.method == 'SystemSound.play') {
              feedback.add(call.method);
            }
            return null;
          });
      await tester.tap(checkbox);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(checkbox).value, isTrue);
      expect(feedback, ['HapticFeedback.vibrate', 'SystemSound.play']);
      expect(
        (await repo.care.list()).where((t) => t.completedAt != null).single.id,
        water,
      );
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('1 plant needs water'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey(fern)));
      await tester.pumpAndSettle();
      expect(find.text('Watered'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        db = await open();
      });
      await start(tester);
      await tester.tap(find.text('Diary'));
      await tester.pumpAndSettle();
      expect(tester.widget<Checkbox>(checkbox).value, isTrue);
    },
  );

  testWidgets('Diary saves reminders for the chosen plant and future day', (
    tester,
  ) async {
    final repo = PlantRepository(db);
    final fern = await repo.insert(plant('Fern'));
    final ivy = await repo.insert(plant('Ivy'));
    await start(tester);
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Diary'));
    final add = find.widgetWithText(OutlinedButton, 'Add Reminder');
    final save = find.widgetWithText(FilledButton, 'Save');
    await tap(add);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tap(find.byType(DropdownButton<int>));
    await tap(find.text('Fern').last);
    await tap(find.text('Choose time'));
    await tap(find.text('OK'));
    await tap(save); // The current minute has already started.
    expect(find.text('Choose a valid future date and time.'), findsOneWidget);
    await tap(find.text('Cancel'));
    expect(await repo.care.list(), isEmpty);

    final today = DateTime.now();
    for (final (offset, name, label) in [
      (1, 'Fern', 'Health check'),
      (2, 'Ivy', 'Check soil before watering'),
    ]) {
      final day = DateTime(today.year, today.month, today.day + offset);
      await tap(add);
      await tap(find.byType(DropdownButton<int>));
      await tap(find.text(name).last);
      await tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Watering'),
        ),
      );
      await tap(find.text(label).last);
      await tap(find.byIcon(Icons.calendar_today));
      final picker = find.byType(DatePickerDialog);
      if (tester.widget<DatePickerDialog>(picker).initialDate!.month !=
          day.month) {
        await tap(
          find.byTooltip(
            MaterialLocalizations.of(tester.element(picker)).nextMonthTooltip,
          ),
        );
      }
      await tap(
        find.descendant(of: picker, matching: find.text('${day.day}')).last,
      );
      await tap(find.text('OK'));
      await tap(find.text('Choose time'));
      await tap(find.text('OK'));
      await tap(save);
      expect(find.text(name), findsOneWidget);
      expect(find.text(label), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      db = await open();
    });
    await start(tester);
    final tasks = tester
        .widget<MyGardenScreen>(find.byType(MyGardenScreen))
        .garden
        .careTasks;
    expect(tasks, hasLength(2));
    for (final (id, offset, type) in [
      (fern, 1, CareTaskType.healthCheck),
      (ivy, 2, CareTaskType.soilCheck),
    ]) {
      final task = tasks.singleWhere((t) => t.plantId == id);
      expect(task.type, type);
      expect(
        DateUtils.dateOnly(task.scheduledAt.toLocal()),
        DateTime(today.year, today.month, today.day + offset),
      );
    }
  });

  testWidgets(
    'Login and Settings restore preferences and preserve the garden on logout',
    (tester) async {
      await SettingsRepository(db).setLoggedIn(false);
      await PlantRepository(db).insert(plant('Basil'));
      await start(tester);
      final inputs = find.byType(TextFormField);
      final login = find.text('Login');
      await tester.tap(login);
      await tester.pump();
      expect(find.text('Enter your username.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
      expect(
        tester
            .widgetList<EditableText>(find.byType(EditableText))
            .last
            .obscureText,
        isTrue,
      );
      Future<void> submit(String password) async {
        await tester.enterText(inputs.first, SessionService.demoUsername);
        await tester.enterText(inputs.last, password);
        await tester.ensureVisible(login);
        await tester.tap(login);
        await tester.pumpAndSettle();
      }

      await submit('wrong');
      expect(find.text('Incorrect username or password.'), findsOneWidget);
      expect(find.byType(AppShell), findsNothing);
      await submit(SessionService.demoPassword);
      expect(find.text('Basil'), findsOneWidget);
      Future<void> openSettings() async {
        await tester.tap(find.byTooltip('Menu'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
      }

      List<bool> preferences() => tester
          .widgetList<SwitchListTile>(find.byType(SwitchListTile))
          .map((tile) => tile.value)
          .toList();
      await openSettings();
      expect(preferences(), [true, false, false]);
      for (final label in [
        'Watering reminders',
        'Weather alerts',
        'Daily care summary',
      ]) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      expect(preferences(), [false, true, true]);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Basil'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        db = await open();
      });
      await start(tester);
      expect(find.text('Basil'), findsOneWidget);
      await openSettings();
      expect(preferences(), [false, true, true]);
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(login, findsOneWidget);
      await submit(SessionService.demoPassword);
      expect(find.text('Basil'), findsOneWidget);
    },
  );

  testWidgets('A database that opens after shell disposal is closed', (
    tester,
  ) async {
    final opening = Completer<Database>();
    await tester.pumpWidget(MainApp(openDatabase: () => opening.future));
    await tester.pumpWidget(const SizedBox.shrink());
    opening.complete(db);
    await tester.pumpAndSettle();
    expect(db.isOpen, isFalse);
  });

  testWidgets('A failed startup offers retry, then loads the garden', (
    tester,
  ) async {
    final first = Completer<Database>();
    var attempts = 0;
    await tester.pumpWidget(
      MainApp(
        openDatabase: () async {
          attempts++;
          if (attempts == 1) return first.future;
          return db;
        },
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    first.completeError(StateError('Open failed'));
    await tester.pumpAndSettle();
    expect(find.byType(MyGardenScreen), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('No plants yet'), findsOneWidget);
  });
}
