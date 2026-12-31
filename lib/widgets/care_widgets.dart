import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';
import 'garden_cards.dart';

const _rounded = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
  side: BorderSide(color: PlantyColors.cardOutline),
);

class LocationWeatherBar extends StatelessWidget {
  const LocationWeatherBar({
    super.key,
    this.location,
    this.condition,
    this.icon,
  });
  final String? location;
  final String? condition;
  final Widget? icon;

  @override
  Widget build(BuildContext context) => Card.outlined(
    shape: _rounded,
    color: PlantyColors.cardSurface,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.location_on_outlined, color: PlantyColors.mossGreen),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              location ?? 'Location unavailable',
              style: GardenCardTheme.text.copyWith(fontSize: 14),
            ),
          ),
          const SizedBox(width: 8),
          if (icon != null && condition != null)
            Tooltip(message: condition!, child: icon!)
          else
            Flexible(
              child: Text(
                condition ?? 'Weather unavailable',
                style: GardenCardTheme.text.copyWith(fontSize: 12),
              ),
            ),
        ],
      ),
    ),
  );
}

class WeatherStats extends StatelessWidget {
  const WeatherStats({super.key, this.temperatureC, this.humidityPercent});
  final num? temperatureC;
  final num? humidityPercent;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (label, value, unit, icon) in [
        ('Temperature', temperatureC, '°C', PlantyIcon.deviceThermostat),
        ('Humidity', humidityPercent, '%', PlantyIcon.waterDrop),
      ]) ...[
        if (label == 'Humidity') const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            label: value == null ? '$label unavailable' : '$label $value$unit',
            excludeSemantics: true,
            child: GardenStatCard(
              label: label,
              value: value == null ? '—' : '$value$unit',
              icon: icon.build(),
            ),
          ),
        ),
      ],
    ],
  );
}

class WeeklyCalendarCard extends StatelessWidget {
  const WeeklyCalendarCard({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onSeeMore,
  });
  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onSeeMore;

  @override
  Widget build(BuildContext context) {
    final selected = selectedDay.toLocal();
    final dates = List.generate(
      7,
      (i) => DateTime(
        selected.year,
        selected.month,
        selected.day - selected.weekday + 1 + i,
      ),
    );
    const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return Card.outlined(
      shape: _rounded,
      color: PlantyColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Watering Calendar',
                    style: GardenCardTheme.text.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onSeeMore,
                  style: TextButton.styleFrom(
                    textStyle: GardenCardTheme.text.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    foregroundColor: PlantyColors.mossGreen,
                  ),
                  child: const Text('See more'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final (i, date) in dates.indexed) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Semantics(
                      label: MaterialLocalizations.of(context)
                          .formatFullDate(date),
                      button: true,
                      selected: date.weekday == selected.weekday,
                      child: Material(
                        color: date.weekday == selected.weekday
                            ? PlantyColors.azulPetroleo.withValues(alpha: .25)
                            : Colors.white,
                        shape: const StadiumBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => onDaySelected(date),
                          child: ExcludeSemantics(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 2,
                              ),
                              child: Column(
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      labels[i],
                                      style: GardenCardTheme.text.copyWith(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${date.day}',
                                    style: GardenCardTheme.text.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CareTaskRow extends StatelessWidget {
  const CareTaskRow({
    super.key,
    required this.plantName,
    required this.description,
    required this.completed,
    this.enableFeedback = true,
    this.onComplete,
  });
  final String plantName;
  final String description;
  final bool completed;
  final bool enableFeedback;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) => Card.outlined(
    color: PlantyColors.cardSurface,
    shape: GardenCardTheme.shape,
    child: CheckboxListTile(
      enableFeedback: enableFeedback,
      value: completed,
      onChanged: completed || onComplete == null ? null : (_) => onComplete!(),
      activeColor: PlantyColors.figLeaf,
      secondary: PlantyIcon.spa.build(size: 20, color: PlantyColors.mossGreen),
      title: Text(
        plantName,
        style: GardenCardTheme.text.copyWith(fontSize: 16),
      ),
      subtitle: Text(
        description,
        style: GardenCardTheme.text.copyWith(fontSize: 14),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    ),
  );
}
