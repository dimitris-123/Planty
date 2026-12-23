import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../models/plant.dart';
import '../theme/app_theme.dart';
import '../widgets/app_navigation.dart';
import '../widgets/plant_detail_widgets.dart';
import 'plant_form_screen.dart';

class PlantDetailsScreen extends StatefulWidget {
  const PlantDetailsScreen({
    super.key,
    required this.garden,
    required this.plantId,
  });

  final GardenState garden;
  final int plantId;

  @override
  State<PlantDetailsScreen> createState() => _PlantDetailsScreenState();
}

class _PlantDetailsScreenState extends State<PlantDetailsScreen> {
  bool _saving = false;
  bool _saveFailed = false;

  Future<void> _water() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.garden.waterPlant(widget.plantId);
    } catch (_) {
      _saveFailed = true;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _details(BuildContext context, Plant plant) {
    final schedule = widget.garden.wateringFor(plant);
    final last = schedule.lastWatering;
    final state = _saving
        ? WateringState.loading
        : schedule.wateredToday
        ? WateringState.watered
        : WateringState.pending;
    final formatDate = MaterialLocalizations.of(context).formatShortDate;
    final lastLabel = last == null
        ? 'Never watered'
        : 'Last watering: ${formatDate(last.toLocal())}';
    final path = plant.photoPath;
    return ListView(
      padding: const EdgeInsets.all(AppTheme.inset),
      children: [
        PlantMediaCarousel(
          images: [if (path != null && path.isNotEmpty) FileImage(File(path))],
        ),
        const SizedBox(height: 14),
        PlantHeaderRow(
          name: plant.name,
          room: plant.room,
          species: plant.species,
          onEdit: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PlantFormScreen(
                garden: widget.garden,
                plantId: widget.plantId,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        WateringStatusBanner(
          state: state,
          lastWatering:
              '$lastLabel\nNext watering: ${formatDate(schedule.nextWatering.toLocal())}',
          frequency: 'Every ${plant.wateringIntervalDays}d',
        ),
        const SizedBox(height: 14),
        const Divider(height: 1, color: PlantyColors.cardOutline),
        const SizedBox(height: 14),
        Text(
          'Care Tasks',
          style: GardenCardTheme.text.copyWith(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 38),
        WaterActionButton(state: state, onWater: _water),
        if (_saveFailed && state == WateringState.pending)
          Semantics(
            liveRegion: true,
            child: Text(
              'Could not save watering. Please try again.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 14),
        NotesCard(note: plant.note),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: DetailsTopBar(onBack: () => Navigator.pop(context)),
    body: SafeArea(
      top: false,
      bottom: false,
      child: ListenableBuilder(
        listenable: widget.garden,
        builder: (context, _) {
          final plant = widget.garden.plants
              .where((p) => p.id == widget.plantId)
              .firstOrNull;
          return plant == null
              ? const Center(child: Text('Plant not found.'))
              : _details(context, plant);
        },
      ),
    ),
    bottomNavigationBar: PlantyBottomNavigationBar(
      selectedIndex: null,
      onDestinationSelected: (index) => Navigator.pop(context, index),
    ),
  );
}
