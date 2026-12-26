import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class DashedOutline extends CustomPainter {
  const DashedOutline(this.corners);

  final BorderRadius corners;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(corners.toRRect(Offset.zero & size).deflate(.5));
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
  bool shouldRepaint(DashedOutline oldDelegate) =>
      oldDelegate.corners != corners;
}
