import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../models/plant.dart';
import '../services/feedback_service.dart';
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
      if (await widget.garden.waterPlant(widget.plantId)) {
        await FeedbackService.watered();
      }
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
        NotesCard(
          note: plant.note,
          onAddNote: () => showDialog<void>(
            context: context,
            builder: (_) => _NoteDialog(
              initialNote: plant.note ?? '',
              onSave: (note) => widget.garden.updateNote(widget.plantId, note),
            ),
          ),
        ),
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

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initialNote, required this.onSave});

  final String initialNote;
  final Future<void> Function(String) onSave;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _form = GlobalKey<FormState>();
  late String _text = widget.initialNote;
  bool _saving = false;
  bool _failed = false;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.onSave(_text.trim());
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      backgroundColor: Colors.white,
      title: const Text('Add Note'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: widget.initialNote,
            autofocus: true,
            enabled: !_saving,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Note'),
            onChanged: (value) => _text = value,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter a note.' : null,
          ),
          if (_failed)
            Semantics(
              liveRegion: true,
              child: Text(
                'Could not save your note. Please try again.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(backgroundColor: PlantyColors.figLeaf),
          child: Text(_saving ? 'Saving…' : 'Save'),
        ),
      ],
    ),
  );
}
