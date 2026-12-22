import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../models/plant.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_fields.dart';
import '../widgets/app_navigation.dart';
import '../widgets/plant_form_widgets.dart';

class PlantFormScreen extends StatefulWidget {
  const PlantFormScreen({super.key, required this.garden});

  final GardenState garden;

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
  static const _intervals = [1, 2, 3, 4, 5, 6, 7, 10, 14, 21, 30];

  String? _room;
  String? _selectedSpecies;
  int? _days = 3;
  bool _reminder = true;
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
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
    final plant = Plant(
      name: _name.text,
      room: _room!,
      species: _selectedSpecies!,
      wateringIntervalDays: _days!,
      reminderEnabled: _reminder,
      createdAt: DateTime.now().toUtc(),
    );
    try {
      await widget.garden.insert(plant);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
      return;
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
          title: 'Add a Plant',
          onBack: () {
            if (!_saving) Navigator.of(context).maybePop();
          },
        ),
        body: SafeArea(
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
          const UploadPhotoContainer(),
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
        PrimaryButton(text: 'Save Plant', onPressed: _save, loading: _saving),
      ],
    ),
  );
}
