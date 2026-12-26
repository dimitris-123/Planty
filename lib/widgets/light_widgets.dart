import 'package:material_ui/material_ui.dart';

import '../models/light_reading.dart';
import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';
import 'dashed_outline.dart';

String _lux(num value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toString();

class LightGauge extends StatelessWidget {
  const LightGauge({super.key, this.lux});
  final num? lux;

  @override
  Widget build(BuildContext context) => Card.outlined(
    shape: GardenCardTheme.shape,
    color: PlantyColors.cardSurface,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
      child: Column(
        children: [
          Text(
            'LIGHT GAUGE',
            style: GardenCardTheme.text.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 116,
            height: 116,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(width: 3, color: PlantyColors.darkPetroleo),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PlantyIcon.sunny.build(
                    size: 20,
                    color: PlantyColors.woodBark,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lux == null ? 'Unavailable' : _lux(lux!),
                    style: GardenCardTheme.text.copyWith(
                      fontSize: lux == null ? 16 : 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'LUX',
                    style: GardenCardTheme.text.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class LightStatus extends StatelessWidget {
  const LightStatus({super.key, this.status, this.assessment});
  final String? status;
  final String? assessment;

  @override
  Widget build(BuildContext context) => Card.outlined(
    shape: GardenCardTheme.shape,
    color: PlantyColors.cardSurface,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            PlantyIcon.sunny.build(size: 24, color: PlantyColors.woodBark),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                status ?? 'Light unavailable',
                style: GardenCardTheme.text.copyWith(fontSize: 14),
              ),
            ),
            if (assessment case final label?)
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.end,
                  style: GardenCardTheme.text.copyWith(fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class LightHistory extends StatelessWidget {
  const LightHistory({super.key, required this.readings});
  final List<LightReading> readings;

  @override
  Widget build(BuildContext context) {
    final dates = MaterialLocalizations.of(context);
    return Card.outlined(
      shape: GardenCardTheme.shape,
      color: PlantyColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Light History',
              style: GardenCardTheme.text.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            if (readings.isEmpty)
              CustomPaint(
                foregroundPainter: const DashedOutline(
                  BorderRadius.all(Radius.circular(8)),
                ),
                child: SizedBox(
                  height: 86,
                  child: Center(
                    child: Text(
                      'No readings yet',
                      style: GardenCardTheme.text.copyWith(fontSize: 14),
                    ),
                  ),
                ),
              )
            else
              for (final reading in readings)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${dates.formatShortDate(reading.timestamp.toLocal())} · ${dates.formatTimeOfDay(TimeOfDay.fromDateTime(reading.timestamp.toLocal()))}',
                          style: GardenCardTheme.text.copyWith(fontSize: 14),
                        ),
                      ),
                      Text(
                        '${_lux(reading.lux)} lx',
                        style: GardenCardTheme.text.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
