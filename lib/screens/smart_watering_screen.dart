import 'package:material_ui/material_ui.dart';

import '../data/garden_state.dart';
import '../models/care_task.dart';
import '../theme/app_theme.dart';
import '../widgets/care_widgets.dart';

class SmartWateringScreen extends StatefulWidget {
  const SmartWateringScreen({
    super.key,
    required this.garden,
    this.onAddReminder,
  });

  final GardenState garden;
  final VoidCallback? onAddReminder;

  @override
  State<SmartWateringScreen> createState() => _SmartWateringScreenState();
}

class _SmartWateringScreenState extends State<SmartWateringScreen> {
  DateTime? _selection;
  final _saving = <(int, int?, DateTime)>{};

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
      if (task.id case final id?) {
        await widget.garden.completeTask(id);
      } else {
        await widget.garden.waterPlant(
          task.plantId,
          occurrence: task.scheduledAt,
        );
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
          const LocationWeatherBar(),
          const SizedBox(height: 12),
          const WeatherStats(),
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
              description: switch (task.type) {
                CareTaskType.watering => 'Watering',
                CareTaskType.soilCheck => 'Check soil before watering',
                CareTaskType.healthCheck => 'Health check',
              },
              completed: task.completedAt != null,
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
            onPressed: widget.onAddReminder,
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
