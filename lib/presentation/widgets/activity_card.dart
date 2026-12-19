import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/entities.dart';

extension ActivityTypeIcon on ActivityType {
  IconData get icon => switch (this) {
    ActivityType.run => Icons.directions_run,
    ActivityType.walk => Icons.directions_walk,
    ActivityType.ride => Icons.directions_bike,
  };
}

/// A recorded activity: stats and the shape of the route (drawn without
/// map tiles, so it works offline and in long lists).
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.activity});
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final a = activity;
    final start = a.startedAt;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/activities/${a.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: p.community.withValues(alpha: 0.15),
                    foregroundColor: p.community,
                    child: Icon(a.type.icon),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.title, style: theme.textTheme.titleMedium),
                        Text(
                          '${dayLabel(a.daysAgo)} at '
                          '${formatMinutes(start.hour * 60 + start.minute)}'
                          ' · ${a.type.label}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Stat('Distance', '${formatKm(a.distanceMeters)} km'),
                  _Stat('Pace', '${formatPace(a.paceSeconds)} /km'),
                  _Stat(
                    'Time',
                    formatElapsed(Duration(seconds: a.movingSeconds)),
                  ),
                ],
              ),
              if (a.route.length > 1) ...[
                const SizedBox(height: 12),
                RouteThumbnail(route: a.route, height: 120),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: theme.textTheme.titleMedium),
          ),
        ],
      ),
    );
  }
}

/// The route's shape on a plain background, start green and end dark.
class RouteThumbnail extends StatelessWidget {
  const RouteThumbnail({super.key, required this.route, this.height = 140});
  final List<TrackPoint> route;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: RouteThumbnailPainter(
              route,
              line: p.community,
              start: p.good,
              end: p.label,
              background: p.fill,
              grid: p.separator.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

class RouteThumbnailPainter extends CustomPainter {
  RouteThumbnailPainter(
    this.route, {
    required this.line,
    required this.start,
    required this.end,
    required this.background,
    required this.grid,
  });

  final List<TrackPoint> route;
  final Color line, start, end, background, grid;

  /// The route's points fitted into [size] with a margin, keeping its
  /// shape (longitude shrinks with the cosine of the latitude).
  static List<Offset> fit(List<TrackPoint> route, Size size, double margin) {
    if (route.isEmpty) return const [];
    final lat0 = route.first.lat * math.pi / 180;
    final xs = [for (final t in route) t.lng * math.cos(lat0)];
    final ys = [for (final t in route) t.lat];
    final minX = xs.reduce(math.min), maxX = xs.reduce(math.max);
    final minY = ys.reduce(math.min), maxY = ys.reduce(math.max);
    final w = size.width - 2 * margin, h = size.height - 2 * margin;
    final spanX = math.max(maxX - minX, 1e-9),
        spanY = math.max(maxY - minY, 1e-9);
    final scale = math.min(w / spanX, h / spanY);
    final dx = margin + (w - spanX * scale) / 2;
    final dy = margin + (h - spanY * scale) / 2;
    return [
      for (var i = 0; i < route.length; i++)
        Offset(dx + (xs[i] - minX) * scale, dy + (maxY - ys[i]) * scale),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var x = size.width / 5; x < size.width; x += size.width / 5) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = size.height / 3; y < size.height; y += size.height / 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final points = fit(route, size, 16);
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final o in points.skip(1)) {
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final white = Paint()..color = Colors.white;
    for (final (o, c) in [(points.first, start), (points.last, end)]) {
      canvas.drawCircle(o, 6, white);
      canvas.drawCircle(o, 4.5, Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(RouteThumbnailPainter old) =>
      old.route != route || old.line != line || old.background != background;
}
