import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planty/data/app_database.dart';
import 'package:planty/data/plant_repository.dart';
import 'package:planty/data/settings_repository.dart';
import 'package:planty/main.dart';
import 'package:planty/models/plant.dart';
import 'package:planty/models/care_task.dart';
import 'package:planty/screens/plant_form_screen.dart';
import 'package:planty/screens/my_garden_screen.dart';
import 'package:planty/services/photo_service.dart';
import 'package:planty/widgets/app_fields.dart';
import 'package:planty/widgets/plant_form_widgets.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _PhotoPicker extends PhotoService {
  _PhotoPicker(Directory root, this.select) : super(storage: () async => root);
  final Future<File?> Function(ImageSource) select;
  @override
  Future<File?> pick(ImageSource source) => select(source);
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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async => call.method == 'initialize' ? false : null,
        );
    directory = await Directory.systemTemp.createTemp('planty_form_');
    addTearDown(() => directory.delete(recursive: true));
    db = await open();
    await SettingsRepository(db).setLoggedIn(true);
    addTearDown(() async {
      if (db.isOpen) await db.close();
    });
  });

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(412, 917),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(MainApp(openDatabase: () async => db));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String label, String option) async {
    await tap(tester, find.widgetWithText(InputDecorator, label));
    await tap(tester, find.text(option).last);
  }

  Future<void> fill(WidgetTester tester) async {
    await tap(tester, find.text('Add More'));
    await tester.enterText(find.byType(TextFormField), '  Luna  ');
    await choose(tester, 'Room', 'Bedroom');
    await choose(tester, 'Species', 'Monstera deliciosa');
    await tap(tester, find.byType(Switch));
    await choose(tester, 'Watering frequency', 'Every 7 days');
  }

  final save = find.text('Save Plant');

  testWidgets(
    'A picked photo survives cache removal and reopening the garden',
    (tester) async {
      final old = File('assets/icons/spa.png').absolute;
      final cache = old.copySync('${directory.path}/picked.png');
      final id = await PlantRepository(db).insert(
        Plant(
          name: 'Fern',
          room: 'Study',
          species: 'Pteris',
          wateringIntervalDays: 3,
          reminderEnabled: true,
          createdAt: DateTime.utc(2025),
          photoPath: old.path,
        ),
      );
      var cancel = true;
      final photos = _PhotoPicker(directory, (source) async {
        if (source == ImageSource.camera) {
          throw PlatformException(code: 'camera_access_denied');
        }
        return cancel ? null : cache;
      });
      await start(tester);
      final garden = tester
          .widget<MyGardenScreen>(find.byType(MyGardenScreen))
          .garden;
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  PlantFormScreen(garden: garden, plantId: id, photos: photos),
            ),
          );
      await tester.pumpAndSettle();
      final upload = find.byType(UploadPhotoContainer);
      Future<void> pick(String source) async {
        await tap(tester, upload);
        await tap(tester, find.text(source));
      }

      await pick('Camera');
      expect(find.textContaining('Could not open the photo'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await pick('Gallery');
      expect(tester.widget<UploadPhotoContainer>(upload).image, FileImage(old));
      final formContext = tester.element(upload);
      await tester.runAsync(() => precacheImage(FileImage(cache), formContext));
      cancel = false;
      await pick('Gallery');
      expect(
        tester.widget<UploadPhotoContainer>(upload).image,
        FileImage(cache),
      );
      // Copy the selected file on the real filesystem outside the widget clock.
      final savePhoto =
          tester
                  .widget<FilledButton>(
                    find.widgetWithText(FilledButton, 'Save Plant'),
                  )
                  .onPressed!
              as Future<void> Function();
      await tester.runAsync(savePhoto);
      final saved = (await PlantRepository(db).getById(id))!.photoPath!;
      final appContext = tester.element(find.byType(Navigator));
      await tester.runAsync(
        () => precacheImage(FileImage(File(saved)), appContext),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PlantFormScreen), findsNothing);
      expect(saved, isNot(old.path));
      expect(saved, isNot(cache.path));
      expect(File(saved).readAsBytesSync(), cache.readAsBytesSync());
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await FileImage(cache).evict();
        await cache.delete();
        db = await open();
      });
      await start(tester);
      final image = find.image(FileImage(File(saved)));
      expect(image, findsOneWidget);
      await tap(tester, find.text('See all'));
      expect(image, findsOneWidget);
      await tap(tester, find.byKey(ValueKey(id)));
      expect(image, findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await FileImage(File(saved)).evict();
    },
  );

  testWidgets(
    'Edit keeps the plant identity and watering history across cancellation and restart',
    (tester) async {
      final repo = PlantRepository(db);
      final plant = Plant(
        name: 'Fern',
        room: 'Study',
        species: 'Pteris',
        wateringIntervalDays: 9,
        reminderEnabled: false,
        note: 'East window',
        createdAt: DateTime.utc(2025),
      );
      final id = await repo.insert(plant);
      final last = DateTime(2026, 12, 1, 10);
      await repo.care.save(
        CareTask(
          plantId: id,
          type: CareTaskType.watering,
          scheduledAt: last,
          completedAt: last,
        ),
      );
      await start(tester);
      await tap(tester, find.text('See all'));
      await tap(tester, find.byKey(ValueKey(id)));
      for (final systemBack in [false, true]) {
        await tap(tester, find.byTooltip('Edit plant'));
        expect(find.text('Study'), findsOneWidget);
        expect(find.text('Pteris'), findsOneWidget);
        expect(find.text('Every 9 days'), findsOneWidget);
        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
        await tester.enterText(find.byType(TextFormField), 'Discard me');
        if (systemBack) {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        } else {
          await tap(tester, find.text('Cancel'));
        }
        expect(find.text('Fern'), findsOneWidget);
        expect((await repo.getAll()).single.toMap(), {
          ...plant.toMap(),
          'id': id,
        });
      }
      await tap(tester, find.byTooltip('Edit plant'));
      await tester.enterText(find.byType(TextFormField), 'Silver fern');
      await choose(tester, 'Watering frequency', 'Every 5 days');
      await tap(tester, save);
      expect(find.text('Silver fern'), findsOneWidget);
      final date = MaterialLocalizations.of(
        tester.element(find.text('Silver fern')),
      ).formatShortDate;
      expect(
        find.textContaining('Next watering: ${date(DateTime(2026, 12, 6))}'),
        findsOneWidget,
      );
      await tap(tester, find.byTooltip('Back'));
      expect(find.text('Silver fern'), findsOneWidget);
      await tap(tester, find.byTooltip('Back'));
      expect(find.text('Silver fern'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        db = await open();
      });
      final reopened = PlantRepository(db);
      expect((await reopened.getAll()).single.toMap(), {
        ...plant.toMap(),
        'id': id,
        'name': 'Silver fern',
        'watering_interval_days': 5,
      });
      expect(
        (await reopened.care.list(plantId: id)).single.completedAt,
        last.toUtc(),
      );
    },
  );

  testWidgets('Rapid saves insert once, refresh Home and survive a restart', (
    tester,
  ) async {
    await start(tester);
    await fill(tester);
    final before = DateTime.now().toUtc();
    // Hold the writer so both taps land while the same save is pending.
    await db.transaction((_) async {
      await tester.tap(save);
      await tester.tap(save);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(PlantFormScreen), findsOneWidget);
    });
    await tester.pumpAndSettle();
    expect(find.byType(PlantFormScreen), findsNothing);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    final plant = (await PlantRepository(db).getAll()).single;
    expect(plant.id, isPositive);
    expect(plant.name, 'Luna');
    expect(plant.room, 'Bedroom');
    expect(plant.species, 'Monstera deliciosa');
    expect(plant.wateringIntervalDays, 7);
    expect(plant.reminderEnabled, isFalse);
    expect(plant.createdAt.isUtc, isTrue);
    expect(plant.createdAt.isBefore(before), isFalse);
    expect(plant.createdAt.isAfter(DateTime.now().toUtc()), isFalse);
    expect(plant.photoPath, isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(db.isOpen, isFalse);
    await tester.runAsync(() async {
      db = await open();
    });
    await start(tester);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect((await PlantRepository(db).getAll()).single.toMap(), plant.toMap());
  });

  testWidgets('A new plant appears first in a garden wider than the screen', (
    tester,
  ) async {
    final repo = PlantRepository(db);
    for (var i = 1; i <= 5; i++) {
      await repo.insert(
        Plant(
          name: 'Fern $i',
          room: 'Living Room',
          species: 'Nephrolepis exaltata',
          wateringIntervalDays: 3,
          reminderEnabled: true,
          createdAt: DateTime.utc(2026),
        ),
      );
    }
    await start(tester);
    await tester.drag(find.byType(ListView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await fill(tester);
    await tap(tester, save);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Luna').hitTestable(), findsOneWidget);
    expect(await repo.getAll(), hasLength(6));
  });

  testWidgets('Invalid input shows field errors without inserting a plant', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Add More'));
    expect(
      tester
          .widget<UploadPhotoContainer>(find.byType(UploadPhotoContainer))
          .onPickPhoto,
      isNull,
    );
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    final frequency = tester.widget<AppDropdown<int>>(
      find.byType(AppDropdown<int>),
    );
    expect(frequency.value, 3);
    for (final invalid in [null, 0, -1]) {
      expect(frequency.validator!(invalid), isNotNull);
    }
    await tester.enterText(find.byType(TextFormField), '   ');
    await tap(tester, save);
    expect(find.text('Enter a plant name.'), findsOneWidget);
    expect(find.text('Select a room.'), findsOneWidget);
    expect(find.text('Select a plant species.'), findsOneWidget);
    expect(await PlantRepository(db).getAll(), isEmpty);
  });

  testWidgets('Both back actions discard a completed form without saving', (
    tester,
  ) async {
    await start(tester);
    await fill(tester);
    await tap(tester, find.byTooltip('Back'));
    expect(find.text('No plants yet'), findsOneWidget);
    await fill(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('No plants yet'), findsOneWidget);
    expect(await PlantRepository(db).getAll(), isEmpty);
  });

  testWidgets('SQLite write failure keeps all inputs for retry at 320 dp', (
    tester,
  ) async {
    await start(tester, size: const Size(320, 568));
    await fill(tester);
    await db.execute('PRAGMA query_only = ON');
    await tap(tester, save);
    expect(find.textContaining('Could not save'), findsOneWidget);
    expect(await PlantRepository(db).getAll(), isEmpty);
    expect(find.text('  Luna  '), findsOneWidget);
    expect(find.text('Bedroom'), findsOneWidget);
    expect(find.text('Monstera deliciosa'), findsOneWidget);
    expect(find.text('Every 7 days'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    await db.execute('PRAGMA query_only = OFF');
    await tap(tester, save);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect((await PlantRepository(db).getAll()).single.wateringIntervalDays, 7);
    expect(tester.takeException(), isNull);
  });
}
