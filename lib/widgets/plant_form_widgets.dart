import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/planty_icon.dart';

const _corners = BorderRadius.all(Radius.circular(16));

/// Displays the parent's current photo and requests a selection or replacement.
class UploadPhotoContainer extends StatelessWidget {
  const UploadPhotoContainer({
    super.key,
    this.image,
    this.label = 'Upload Plant Photo',
    this.onPickPhoto,
  });

  final ImageProvider? image;
  final String label;
  final VoidCallback? onPickPhoto;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.inset),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GardenCardTheme.text.copyWith(
            fontSize: 14,
            height: 20 / 14,
            letterSpacing: .25,
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: onPickPhoto != null,
      label: label,
      onTap: onPickPhoto,
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        height: 210,
        child: Material(
          color: PlantyColors.cardSurface,
          borderRadius: _corners,
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            foregroundPainter: const _UploadOutline(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (image case final photo?)
                  Image(
                    image: photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => placeholder,
                  )
                else
                  placeholder,
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onPickPhoto),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UploadOutline extends CustomPainter {
  const _UploadOutline();

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(_corners.toRRect(Offset.zero & size).deflate(.5));
    final dashes = Path();
    for (final edge in outline.computeMetrics()) {
      for (double offset = 0; offset < edge.length; offset += 8) {
        dashes.addPath(
          edge.extractPath(offset, math.min(offset + 4, edge.length)),
          Offset.zero,
        );
      }
    }
    canvas.drawPath(
      dashes,
      Paint()
        ..color = PlantyColors.cardOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_UploadOutline oldDelegate) => false;
}

/// A controlled watering reminder. The parent owns the switch value.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Watering Reminder',
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Card.outlined(
      color: PlantyColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: _corners,
        side: BorderSide(color: PlantyColors.cardOutline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.inset),
          child: Row(
            children: [
              PlantyIcon.waterDrop.build(
                size: 24,
                color: PlantyColors.mossGreen,
              ),
              const SizedBox(width: AppTheme.gap),
              Expanded(
                child: Text(
                  label,
                  style: GardenCardTheme.text.copyWith(
                    fontSize: 16,
                    height: 24 / 16,
                    letterSpacing: .15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: PlantyColors.figLeaf,
                activeThumbColor: Theme.of(context).colorScheme.onPrimary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
