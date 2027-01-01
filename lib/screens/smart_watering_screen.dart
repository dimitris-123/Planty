import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../models/care_task.dart';
import '../services/feedback_service.dart';
import '../services/weather_service.dart';
import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';
import '../widgets/app_fields.dart';
import '../widgets/care_widgets.dart';

String _taskLabel(CareTaskType type) => switch (type) {
  CareTaskType.watering => 'Watering',
  CareTaskType.soilCheck => 'Check soil before watering',
  CareTaskType.healthCheck => 'Health check',
};

class SmartWateringScreen extends StatefulWidget {
  const SmartWateringScreen({
    super.key,
    required this.garden,
    required this.active,
  });

  final GardenState garden;
  final bool active;

  @override
  State<SmartWateringScreen> createState() => _SmartWateringScreenState();
}

class _SmartWateringScreenState extends State<SmartWateringScreen> {
  DateTime? _selection;
  final _saving = <(int, int?, DateTime)>{};

  Future<void> _addReminder(DateTime day) async {
    final garden = widget.garden;
    final id = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ReminderDialog(garden: garden, selectedDay: day),
    );
    if (id == null || !mounted) return;
    final task = garden.careTasks.firstWhere((task) => task.id == id);
    setState(() => _selection = task.scheduledAt.toLocal());
  }

  Future<void> _pickDay(DateTime selected) async {
    final years = [
      1900,
      2100,
      selected.year,
      for (final task in widget.garden.calendarTasks)
        task.scheduledAt.toLocal().year,
    ]..sort();
    final day = await showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: DateTime(years.first),
      lastDate: DateTime(years.last, 12, 31),
    );
    if (day != null && mounted) setState(() => _selection = day);
  }

  Future<void> _complete(CareTask task) async {
    final key = (task.plantId, task.id, task.scheduledAt);
    if (_saving.contains(key)) return;
    setState(() => _saving.add(key));
    try {
      final saved = task.id != null
          ? await widget.garden.completeTask(task.id!)
          : await widget.garden.waterPlant(
              task.plantId,
              occurrence: task.scheduledAt,
            );
      if (saved && task.type == CareTaskType.watering) {
        await FeedbackService.watered();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not complete the task. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving.remove(key));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.garden,
    builder: (context, _) {
      final garden = widget.garden;
      final today = garden.now.toLocal();
      final day = _selection ?? today;
      final plants = {for (final p in garden.plants) p.id!: p};
      final tasks =
          garden.calendarTasks
              .where((t) => DateUtils.isSameDay(t.scheduledAt.toLocal(), day))
              .toList()
            ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      final selectedDate = MaterialLocalizations.of(context)
          .formatMediumDate(day);
      return ListView(
        padding: const EdgeInsets.all(AppTheme.inset),
        children: [
          Text(
            'Smart Watering',
            style: GardenCardTheme.text.copyWith(fontSize: 22, height: 28 / 22),
          ),
          const SizedBox(height: 12),
          if (widget.active) const _WeatherSection(),
          const SizedBox(height: 12),
          WeeklyCalendarCard(
            selectedDay: day,
            onDaySelected: (d) => setState(() => _selection = d),
            onSeeMore: () => _pickDay(day),
          ),
          const SizedBox(height: 12),
          Text(
            DateUtils.isSameDay(today, day)
                ? "Today's Care"
                : 'Care for $selectedDate',
            style: GardenCardTheme.text.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          if (tasks.isEmpty)
            Text(
              'No care tasks scheduled',
              style: GardenCardTheme.text.copyWith(fontSize: 14),
            ),
          for (final task in tasks) ...[
            CareTaskRow(
              key: ValueKey((task.plantId, task.id, task.scheduledAt)),
              plantName: plants[task.plantId]!.name,
              description: _taskLabel(task.type),
              completed: task.completedAt != null,
              enableFeedback: task.type != CareTaskType.watering,
              onComplete:
                  _saving.contains((task.plantId, task.id, task.scheduledAt)) ||
                      (task.id == null &&
                          garden
                              .wateringFor(plants[task.plantId]!)
                              .wateredToday)
                  ? null
                  : () => _complete(task),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: plants.isEmpty ? null : () => _addReminder(day),
            icon: const Icon(Icons.add),
            label: const Text('Add Reminder'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              textStyle: GardenCardTheme.text.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _WeatherSection extends StatefulWidget {
  const _WeatherSection();

  @override
  State<_WeatherSection> createState() => _WeatherSectionState();
}

class _WeatherSectionState extends State<_WeatherSection> {
  late final _weather = WeatherService.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<LocalWeather>(
    future: _weather,
    builder: (context, snapshot) {
      final weather = snapshot.data;
      final (condition, icon) = switch (weather?.weatherCode) {
        0 => ('Clear sky', PlantyIcon.sunny),
        1 || 2 || 3 => ('Cloud cover', PlantyIcon.partlyCloudyDay),
        45 || 48 => ('Fog', null),
        71 || 73 || 75 || 77 || 85 || 86 => ('Snow', null),
        95 || 96 || 99 => ('Thunderstorm', null),
        final int code when code >= 51 && code <= 82 => (
          'Precipitation',
          PlantyIcon.rainy,
        ),
        _ => (
          snapshot.connectionState == ConnectionState.done
              ? 'Weather unavailable'
              : 'Loading weather…',
          null,
        ),
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LocationWeatherBar(
            location:
                weather?.location ??
                (snapshot.hasError ? null : 'Weather location'),
            condition: condition,
            icon: icon?.build(size: 24, color: PlantyColors.woodBark),
          ),
          const SizedBox(height: 12),
          WeatherStats(
            temperatureC: weather?.temperatureC,
            humidityPercent: weather?.humidityPercent,
          ),
          if (weather?.temperatureC != null)
            Text(
              'Weather data by Open-Meteo',
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      );
    },
  );
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog({required this.garden, required this.selectedDay});

  final GardenState garden;
  final DateTime selectedDay;

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  int? _plantId;
  CareTaskType _type = CareTaskType.watering;
  late DateTime _day = widget.selectedDay.isBefore(widget.garden.now)
      ? widget.garden.now.toLocal()
      : widget.selectedDay;
  TimeOfDay? _time;
  bool _saving = false;
  String? _error;

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(widget.garden.now.toLocal());
    final initial = _day.isBefore(today) ? today : _day;
    final day = await showDatePicker(
      context: context,
      firstDate: today,
      initialDate: initial,
      lastDate: DateTime(initial.year > 2100 ? initial.year : 2100, 12, 31),
    );
    if (day != null && mounted) setState(() => _day = day);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.fromDateTime(widget.garden.now.toLocal()),
    );
    if (time != null && mounted) setState(() => _time = time);
  }

  Future<void> _save() async {
    final plantId = _plantId;
    final time = _time;
    if (_saving || plantId == null || time == null) return;
    final date = DateTime(
      _day.year,
      _day.month,
      _day.day,
      time.hour,
      time.minute,
    );
    if (!date.isAfter(widget.garden.now) || date.hour != time.hour) {
      setState(() => _error = 'Choose a valid future date and time.');
      return;
    }
    setState(() => _saving = true);
    try {
      final id = await widget.garden.saveReminder(
        CareTask(plantId: plantId, type: _type, scheduledAt: date),
      );
      if (mounted) Navigator.pop(context, id);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save your reminder. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      title: const Text('Add Reminder'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDropdown<int>(
            label: 'Plant',
            hint: 'Select a plant',
            value: _plantId,
            items: [
              for (final plant in widget.garden.plants)
                DropdownMenuItem(value: plant.id, child: Text(plant.name)),
            ],
            onChanged: _saving ? null : (id) => setState(() => _plantId = id),
          ),
          const SizedBox(height: 12),
          AppDropdown<CareTaskType>(
            label: 'Care task',
            value: _type,
            items: [
              for (final type in CareTaskType.values)
                DropdownMenuItem(value: type, child: Text(_taskLabel(type))),
            ],
            onChanged: _saving ? null : (type) => setState(() => _type = type!),
          ),
          TextButton.icon(
            onPressed: _saving ? null : _pickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(
              MaterialLocalizations.of(context).formatMediumDate(_day),
            ),
          ),
          TextButton.icon(
            onPressed: _saving ? null : _pickTime,
            icon: const Icon(Icons.access_time),
            label: Text(_time?.format(context) ?? 'Choose time'),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving || _plantId == null || _time == null
              ? null
              : _save,
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
