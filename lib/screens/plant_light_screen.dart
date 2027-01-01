import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../data/light_repository.dart';
import '../models/light_reading.dart';
import '../services/light_sensor_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_fields.dart';
import '../widgets/light_widgets.dart';

class PlantLightScreen extends StatefulWidget {
  const PlantLightScreen({
    super.key,
    required this.garden,
    required this.repository,
    required this.active,
  });

  final GardenState garden;
  final LightRepository repository;
  final bool active;

  @override
  State<PlantLightScreen> createState() => _PlantLightScreenState();
}

class _PlantLightScreenState extends State<PlantLightScreen> {
  int? _selected;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.garden,
    builder: (context, _) {
      final plants = widget.garden.plants;
      final selected = plants.any((p) => p.id == _selected) ? _selected : null;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Plant Lighting',
              style: GardenCardTheme.text.copyWith(
                fontSize: 22,
                height: 28 / 22,
              ),
            ),
            const SizedBox(height: 12),
            AppDropdown<int>(
              label: 'Select Plant',
              hint: plants.isEmpty
                  ? 'No plants in your garden'
                  : 'Pick a plant...',
              value: selected,
              items: [
                for (final plant in plants)
                  DropdownMenuItem(value: plant.id, child: Text(plant.name)),
              ],
              onChanged: plants.isEmpty
                  ? null
                  : (id) => setState(() => _selected = id),
            ),
            const SizedBox(height: 12),
            if (selected != null && widget.active)
              _Measurement(
                key: ValueKey(selected),
                plantId: selected,
                repository: widget.repository,
              )
            else ...[
              const LightGauge(),
              const SizedBox(height: 12),
              LightStatus(
                status: plants.isEmpty
                    ? 'Add a plant to measure light.'
                    : 'Select a plant to measure light.',
              ),
              const SizedBox(height: 12),
              const LightHistory(readings: []),
            ],
          ],
        ),
      );
    },
  );
}

class _Measurement extends StatefulWidget {
  const _Measurement({
    super.key,
    required this.plantId,
    required this.repository,
  });
  final int plantId;
  final LightRepository repository;

  @override
  State<_Measurement> createState() => _MeasurementState();
}

class _MeasurementState extends State<_Measurement> {
  late Future<List<LightReading>> _history;
  late final StreamSubscription<double?> _subscription;
  final _samples = <double>[];
  Timer? _window;
  bool _sampleTaken = false;
  bool _saveFailed = false;
  bool _unavailable = false;
  double? _lux;

  @override
  void initState() {
    super.initState();
    _history = widget.repository.history(widget.plantId);
    _subscription = LightSensorService.lux.listen(_onReading);
  }

  void _onReading(double? lux) {
    if (!mounted) return;
    if (lux == null) {
      _window?.cancel();
      _window = null;
      _samples.clear();
    } else if (!_sampleTaken) {
      _samples.add(lux);
      // Save one representative sample per visit, while the gauge stays live.
      _window ??= Timer(const Duration(seconds: 3), _save);
    }
    if (_lux != lux || _unavailable != (lux == null)) {
      setState(() {
        _lux = lux;
        _unavailable = lux == null;
      });
    }
  }

  Future<void> _save() async {
    _sampleTaken = true;
    try {
      await widget.repository.saveSample(widget.plantId, _samples);
      if (mounted) {
        setState(() => _history = widget.repository.history(widget.plantId));
      }
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  @override
  void dispose() {
    _window?.cancel();
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (label, band) = switch (_lux) {
      null => (
        _unavailable ? 'Light sensor unavailable' : 'Waiting for a reading',
        null,
      ),
      < 500 => ('Low light', 'Below 500 lx'),
      < 10000 => ('Moderate light', '500 to <10,000 lx'),
      _ => ('Bright light', '10,000 lx or more'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LightGauge(lux: _lux),
        const SizedBox(height: 12),
        LightStatus(
          status: label,
          assessment: band == null ? null : 'Indicative range\n$band',
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<LightReading>>(
          future: _history,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text('Light history unavailable.');
            }
            if (!snapshot.hasData) return const Text('Loading light history…');
            return LightHistory(readings: snapshot.requireData);
          },
        ),
        if (_saveFailed) const Text('Could not save this light reading.'),
      ],
    );
  }
}
