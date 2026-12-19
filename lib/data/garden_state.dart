import 'package:flutter/foundation.dart';

import '../models/plant.dart';
import 'plant_repository.dart';

class GardenState extends ChangeNotifier {
  GardenState(this._repository);

  final PlantRepository _repository;
  List<Plant> _plants = const [];
  bool _disposed = false;

  List<Plant> get plants => _plants;

  Future<void> load() async {
    _publish(await _repository.getAll());
  }

  Future<int> insert(Plant plant) => _write((repo) => repo.insert(plant));

  Future<void> update(Plant plant) => _write((repo) => repo.update(plant));

  Future<T> _write<T>(Future<T> Function(PlantRepository) write) async {
    final (result, plants) = await _repository.transaction((repo) async {
      final result = await write(repo);
      return (result, await repo.getAll());
    });
    _publish(plants);
    return result;
  }

  void _publish(List<Plant> plants) {
    if (_disposed) return;
    _plants = plants;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
