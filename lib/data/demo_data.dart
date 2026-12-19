import '../models/plant.dart';
import 'plant_repository.dart';

Future<void> insertDemoPlants(PlantRepository repository) async {
  final now = DateTime.now().toUtc();
  await repository.insert(
    Plant(
      name: 'Monstera',
      room: 'Living Room',
      species: 'Monstera deliciosa',
      wateringIntervalDays: 7,
      reminderEnabled: true,
      createdAt: now,
    ),
  );
  await repository.insert(
    Plant(
      name: 'Boston Fern',
      room: 'Bedroom',
      species: 'Nephrolepis exaltata',
      wateringIntervalDays: 3,
      reminderEnabled: false,
      createdAt: now,
    ),
  );
}
