import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/palette.dart';
import '../../../core/utils/format.dart';

/// One ring: how far [value] has come towards [goal].
class RingValue {
  const RingValue({
    required this.label,
    required this.value,
    required this.goal,
    required this.color,
    this.unit = '',
  });

  final String label;
  final int value;
  final int goal;
  final Color color;

  /// Spoken after the numbers, such as "minutes".
  final String unit;

  /// How much of the ring is drawn, 0 to 1. Past the goal it stays full.
  double get fraction => goal <= 0 ? 0 : (value / goal).clamp(0.0, 1.0);

  bool get closed => goal > 0 && value >= goal;

  String get spoken =>
      '$label ${formatCount(value)} of ${formatCount(goal)}'
      '${unit.isEmpty ? '' : ' $unit'}';
}

/// Apple-style concentric rings, outermost first. They fill in once when
/// they appear, unless the phone asks for less motion.
class ActivityRings extends StatelessWidget {
  const ActivityRings({
    super.key,
    required this.rings,
    this.size = 128,
    this.stroke = 14,
  });

  final List<RingValue> rings;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final track = AppPalette.of(context).ringTrack;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      image: true,
      label: rings.map((r) => r.spoken).join(', '),
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: still ? Duration.zero : const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) =>
              CustomPaint(painter: RingsPainter(rings, stroke, track, t)),
        ),
      ),
    );
  }
}

class RingsPainter extends CustomPainter {
  RingsPainter(this.rings, this.stroke, this.trackOpacity, this.progress);
  final List<RingValue> rings;
  final double stroke, trackOpacity, progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    var radius = size.shortestSide / 2 - stroke / 2;
    for (final r in rings) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(
        center,
        radius,
        paint..color = r.color.withValues(alpha: trackOpacity),
      );
      final sweep = 2 * math.pi * r.fraction * progress;
      if (sweep > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          -math.pi / 2,
          sweep,
          false,
          paint..color = r.color,
        );
      }
      radius -= stroke + 2;
      if (radius <= stroke / 2) break;
    }
  }

  @override
  bool shouldRepaint(RingsPainter old) =>
      old.progress != progress ||
      old.trackOpacity != trackOpacity ||
      old.rings.length != rings.length ||
      [
        for (var i = 0; i < rings.length; i++)
          old.rings[i].fraction != rings[i].fraction ||
              old.rings[i].color != rings[i].color,
      ].any((changed) => changed);
}
