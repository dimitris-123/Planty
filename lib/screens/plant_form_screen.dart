import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../models/plant.dart';
import '../services/photo_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_fields.dart';
import '../widgets/app_navigation.dart';
import '../widgets/plant_form_widgets.dart';

class PlantFormScreen extends StatefulWidget {
  const PlantFormScreen({
    super.key,
    required this.garden,
    this.plantId,
    this.photos = const PhotoService(),
  });

  final GardenState garden;
  final int? plantId;
  final PhotoService photos;

  @override
  State<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends State<PlantFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  late final _rooms = {
    'Living Room',
    'Bedroom',
    'Kitchen',
    'Bathroom',
    'Office',
    'Balcony',
    for (final plant in widget.garden.plants) plant.room,
  };
  late final _species = {
    'Monstera deliciosa',
    'Nephrolepis exaltata',
    'Aloe vera',
    'Ficus elastica',
    'Epipremnum aureum',
    'Dracaena trifasciata',
    for (final plant in widget.garden.plants) plant.species,
  };
  final _intervals = [1, 2, 3, 4, 5, 6, 7, 10, 14, 21, 30];
  Plant? _original;
  File? _picked;
  bool _picking = false;

  String? _room;
  String? _selectedSpecies;
  int? _days = 3;
  bool _reminder = true;
  bool _saving = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.plantId == null) return;
    final plant = widget.garden.plants
        .where((p) => p.id == widget.plantId)
        .firstOrNull;
    if (plant == null) return;
    _original = plant;
    _name.text = plant.name;
    _room = plant.room;
    _selectedSpecies = plant.species;
    _reminder = plant.reminderEnabled;
    _days = plant.wateringIntervalDays;
    if (!_intervals.contains(_days)) {
      _intervals.add(plant.wateringIntervalDays);
      _intervals.sort();
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_picking || _saving) return;
    setState(() => _picking = true);
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Camera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                title: const Text('Gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (source == null || !mounted) return;
      final photo = await widget.photos.pick(source);
      if (mounted && photo != null) setState(() => _picked = photo);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open the photo. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _save() async {
    if (_saving || _picking) return;
    FocusScope.of(context).unfocus();
    final errors = _form.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (errors.first.mounted) {
          Scrollable.ensureVisible(errors.first.context, alignment: .5);
        }
      });
      return;
    }

    setState(() {
      _saving = true;
      _failed = false;
    });
    final photos = widget.photos;
    final garden = widget.garden;
    File? stored;
    try {
      if (_picked case final selected?) stored = await photos.store(selected);
      if (!mounted) {
        if (stored != null) await photos.discard(stored);
        return;
      }
      final plant = Plant(
        id: widget.plantId,
        name: _name.text,
        room: _room!,
        species: _selectedSpecies!,
        wateringIntervalDays: _days!,
        reminderEnabled: _reminder,
        createdAt: _original?.createdAt ?? DateTime.now().toUtc(),
        photoPath: stored?.path,
      );
      if (widget.plantId == null) {
        await widget.garden.insert(plant);
      } else {
        await widget.garden.updateDetails(plant);
      }
    } catch (_) {
      if (stored != null) await photos.discard(stored);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
      return;
    }
    final old = _original?.photoPath;
    if (stored != null &&
        old != null &&
        !garden.plants.any((p) => p.photoPath == old)) {
      await photos.discard(File(old));
    }
    if (mounted) Navigator.of(context).pop();
  }

  List<DropdownMenuItem<String>> _options(Set<String> values) => [
    for (final value in values)
      DropdownMenuItem(
        value: value,
        child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        hintColor: PlantyColors.mossGreen,
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          suffixIconColor: PlantyColors.mossGreen,
          contentPadding: const EdgeInsetsDirectional.fromSTEB(
            12,
            AppTheme.inset,
            AppTheme.inset,
            AppTheme.inset,
          ),
        ),
        colorScheme: theme.colorScheme.copyWith(
          primary: PlantyColors.figLeaf,
          onSurface: PlantyColors.mossGreen,
          onSurfaceVariant: PlantyColors.mossGreen,
          outline: PlantyColors.cardOutline,
          surface: Colors.white,
        ),
        textTheme: theme.textTheme.apply(
          fontFamily: 'Google Sans Flex',
          bodyColor: PlantyColors.mossGreen,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: SubpageTopBar(
          title: widget.plantId == null ? 'Add a Plant' : 'Edit Plant',
          onBack: () {
            if (!_saving) Navigator.of(context).maybePop();
          },
        ),
        body: widget.plantId != null && _original == null
            ? const Center(child: Text('Plant not found.'))
            : SafeArea(
                top: false,
                child: Form(
                  key: _form,
                  canPop: !_saving,
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  child: Column(
                    children: [
                      Expanded(child: _buildFields()),
                      _buildSaveAction(theme),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildFields() => SingleChildScrollView(
    padding: const EdgeInsets.all(AppTheme.inset),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    child: AbsorbPointer(
      absorbing: _saving,
      child: Column(
        spacing: AppTheme.inset,
        children: [
          UploadPhotoContainer(
            onPickPhoto: _picking || _saving ? null : _pickPhoto,
            image: switch (_picked?.path ?? _original?.photoPath) {
              final String path when path.isNotEmpty => FileImage(File(path)),
              _ => null,
            },
          ),
          AppTextField(
            label: 'Plant Name',
            hint: 'e.g., Monstera Deliciosa',
            controller: _name,
            enabled: !_saving,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Enter a plant name.' : null,
          ),
          AppDropdown<String>(
            label: 'Room',
            hint: 'Select room (e.g., Living Room)',
            value: _room,
            items: _options(_rooms),
            onChanged: (value) => _room = value,
            validator: (value) =>
                _rooms.contains(value) ? null : 'Select a room.',
          ),
          AppDropdown<String>(
            label: 'Species',
            hint: 'Select plant species',
            value: _selectedSpecies,
            items: _options(_species),
            onChanged: (value) => _selectedSpecies = value,
            validator: (value) =>
                _species.contains(value) ? null : 'Select a plant species.',
          ),
          ReminderCard(
            value: _reminder,
            onChanged: (value) => setState(() => _reminder = value),
          ),
          AppDropdown<int>(
            label: 'Watering frequency',
            value: _days,
            items: [
              for (final days in _intervals)
                DropdownMenuItem(
                  value: days,
                  child: Text(days == 1 ? 'Every day' : 'Every $days days'),
                ),
            ],
            onChanged: (value) => _days = value,
            validator: (value) =>
                value == null || value <= 0 || !_intervals.contains(value)
                ? 'Select a valid watering interval.'
                : null,
          ),
        ],
      ),
    ),
  );

  Widget _buildSaveAction(ThemeData theme) => Padding(
    padding: const EdgeInsets.all(AppTheme.inset),
    child: Column(
      spacing: AppTheme.gap,
      children: [
        if (_failed)
          Semantics(
            liveRegion: true,
            child: Text(
              'Could not save your plant. Please try again.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        if (widget.plantId != null)
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        PrimaryButton(text: 'Save Plant', onPressed: _save, loading: _saving),
      ],
    ),
  );
}
