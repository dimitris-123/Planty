import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:planty/data/app_database.dart';
import 'package:planty/data/garden_state.dart';
import 'package:planty/data/plant_repository.dart';
import 'package:planty/models/plant.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Plant plant(
  String name, {
  int? id,
  String room = 'Kitchen',
  int interval = 3,
}) => Plant(
  id: id,
  name: name,
  room: room,
  species: 'Nephrolepis',
  wateringIntervalDays: interval,
  reminderEnabled: true,
  createdAt: DateTime.utc(2026, 12, 19),
);

void main() {
  sqfliteFfiInit();
  late Directory directory;
  late Database db;
  late PlantRepository repository;

  Future<void> open({bool demo = false}) async {
    db = await AppDatabase.open(
      path: File.fromUri(directory.uri.resolve('planty.db')).path,
      factory: databaseFactoryFfi,
      seedDemoPlants: demo,
    );
    repository = PlantRepository(db);
  }

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('planty_repo_');
    addTearDown(() => directory.delete(recursive: true));
    addTearDown(() async {
      if (db.isOpen) await db.close();
    });
  });

  test(
    'SQLite assigns IDs and edits survive reopening without duplicates',
    () async {
      await open();
      expect(await repository.getAll(), isEmpty);
      final fern = plant('Fern');
      final ivy = Plant(
        name: 'Ivy',
        room: 'Bedroom',
        species: 'Hedera helix',
        wateringIntervalDays: 5,
        reminderEnabled: false,
        createdAt: DateTime.utc(2026, 12, 18),
        photoPath: 'ivy.jpg',
        note: 'East window',
      );
      final first = await repository.insert(fern);
      final second = await repository.insert(ivy);
      expect(first, isNot(second));
      expect((await repository.getAll()).map((p) => p.id), [first, second]);
      expect((await repository.getById(second))!.toMap(), {
        ...ivy.toMap(),
        'id': second,
      });
      final edited = plant(
        "Fern's new name",
        id: first,
        room: 'Hall',
        interval: 4,
      );
      await repository.update(edited);
      expect((await repository.getById(first))!.toMap(), edited.toMap());
      await db.close();
      await open(demo: true);
      final reloaded = GardenState(repository);
      addTearDown(reloaded.dispose);
      await reloaded.load();
      expect(reloaded.plants.map((p) => p.toMap()), [
        edited.toMap(),
        {...ivy.toMap(), 'id': second},
      ]);
    },
  );

  test('Invalid IDs and data cannot create or overwrite plants', () async {
    await open();
    final draft = plant('Fern');
    final id = await repository.insert(draft);
    final saved = (await repository.getById(id))!;
    await expectLater(repository.insert(saved), throwsArgumentError);
    await expectLater(repository.update(draft), throwsArgumentError);
    await expectLater(
      repository.update(plant('Unknown', id: id + 1)),
      throwsStateError,
    );
    expect(await repository.getById(id + 1), isNull);
    for (final invalid in [0, -1]) {
      await expectLater(repository.getById(invalid), throwsArgumentError);
      expect(() => plant('Fern', id: invalid), throwsArgumentError);
      expect(() => plant('Fern', interval: invalid), throwsArgumentError);
    }
    expect(() => plant('  '), throwsArgumentError);
    expect((await repository.getAll()).single.toMap(), saved.toMap());
  });

  test(
    'Two listeners share immutable snapshots after each committed change',
    () async {
      await open();
      final state = GardenState(repository);
      addTearDown(state.dispose);
      final first = <List<Plant>>[];
      final second = <List<Plant>>[];
      state.addListener(() => first.add(state.plants));
      state.addListener(() => second.add(state.plants));
      await state.load();
      final id = await state.insert(plant('Fern'));
      await state.insert(plant('Ivy'));
      await state.update(plant('New Fern', id: id));
      expect(first.map((list) => list.map((p) => p.name)), [
        <String>[],
        ['Fern'],
        ['Fern', 'Ivy'],
        ['New Fern', 'Ivy'],
      ]);
      expect(second, hasLength(first.length));
      for (final (index, snapshot) in first.indexed) {
        expect(second[index], same(snapshot));
      }
      expect(() => state.plants.clear(), throwsUnsupportedError);
      await expectLater(state.insert(state.plants.first), throwsArgumentError);
      await expectLater(
        state.update(plant('Missing', id: 999)),
        throwsStateError,
      );
      expect(first, hasLength(4));
      expect(second, hasLength(4));
      expect(state.plants, same(first.last));
    },
  );

  test(
    'Concurrent writes retain both plants and failed reads roll back writes',
    () async {
      await open();
      final state = GardenState(repository);
      addTearDown(state.dispose);
      final ids = await Future.wait([
        state.insert(plant('Fern')),
        state.insert(plant('Ivy')),
      ]);
      expect(state.plants.map((p) => p.id), unorderedEquals(ids));
      await expectLater(
        repository.transaction((repo) async {
          await repo.insert(plant('Unsaved'));
          await repo.getById(0);
        }),
        throwsArgumentError,
      );
      expect(
        (await repository.getAll()).map((p) => p.id),
        unorderedEquals(ids),
      );
    },
  );

  test('Reopening an existing empty database never adds demo plants', () async {
    await open();
    await db.close();
    await open(demo: true);
    expect(await repository.getAll(), isEmpty);
  });

  test('Demo plants are opt-in and only inserted during creation', () async {
    await open(demo: true);
    final initial = await repository.getAll();
    expect(initial, hasLength(2));
    await db.close();
    await open(demo: true);
    expect(
      (await repository.getAll()).map((p) => p.toMap()),
      initial.map((p) => p.toMap()),
    );
  });
}
