import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../domain/entities/entities.dart';
import '../providers/activities_providers.dart';

/// OpenStreetMap with the route in orange, its start in green and the
/// phone's position as a blue dot. The credit line is shown by the screen.
class RouteMap extends ConsumerStatefulWidget {
  const RouteMap({
    super.key,
    required this.route,
    this.current,
    this.follow = false,
    this.fitRoute = false,
    this.interactive = true,
  });

  final List<TrackPoint> route;
  final TrackPoint? current;

  /// Keep the blue dot in the middle as it moves.
  final bool follow;

  /// Zoom so the whole route shows (activity detail).
  final bool fitRoute;
  final bool interactive;

  @override
  ConsumerState<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends ConsumerState<RouteMap> {
  final _controller = MapController();
  var _ready = false;

  /// Islamabad, until the phone has a position.
  static const _fallback = LatLng(33.6844, 73.0479);

  @override
  void didUpdateWidget(RouteMap old) {
    super.didUpdateWidget(old);
    final c = widget.current;
    if (!widget.follow || !_ready || c == null) return;
    if (old.current?.lat == c.lat && old.current?.lng == c.lng) return;
    final zoom = _controller.camera.zoom < 15 ? 16.0 : _controller.camera.zoom;
    _controller.move(LatLng(c.lat, c.lng), zoom);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final points = [for (final t in widget.route) LatLng(t.lat, t.lng)];
    final c = widget.current;
    final current = c == null ? null : LatLng(c.lat, c.lng);
    final fit = widget.fitRoute && points.length > 1
        ? CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(points),
            padding: const EdgeInsets.all(40),
          )
        : null;
    return Semantics(
      label: points.length > 1 ? 'Map of the route' : 'Map',
      child: FlutterMap(
        mapController: _controller,
        options: MapOptions(
          initialCenter: current ?? (points.isEmpty ? _fallback : points.last),
          initialZoom: current == null && points.isEmpty ? 12 : 16,
          initialCameraFit: fit,
          backgroundColor: dark
              ? const Color(0xFF1D2023)
              : const Color(0xFFECE7DF),
          interactionOptions: InteractionOptions(
            flags: widget.interactive
                ? InteractiveFlag.all & ~InteractiveFlag.rotate
                : InteractiveFlag.none,
          ),
          onMapReady: () => _ready = true,
        ),
        children: [
          if (ref.watch(mapTilesProvider))
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // OpenStreetMap blocks apps that do not say who they are.
              userAgentPackageName: 'edu.cs442.fitness_habit_tracker',
              tileBuilder: dark ? darkModeTileBuilder : null,
            ),
          if (points.length > 1)
            PolylineLayer(
              polylines: [
                Polyline(points: points, color: p.community, strokeWidth: 6),
              ],
            ),
          MarkerLayer(
            markers: [
              if (points.isNotEmpty)
                Marker(
                  point: points.first,
                  width: 18,
                  height: 18,
                  child: _Dot(color: p.good, border: 2.5),
                ),
              if (current != null)
                Marker(
                  point: current,
                  width: 44,
                  height: 44,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.tint.withValues(alpha: 0.2),
                    ),
                    child: Center(
                      child: SizedBox.square(
                        dimension: 18,
                        child: _Dot(color: p.tint, border: 3),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.border});
  final Color color;
  final double border;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(color: Colors.white, width: border),
    ),
  );
}

/// The credit OpenStreetMap asks for wherever its map is shown.
class MapCredit extends StatelessWidget {
  const MapCredit({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.card.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          '© OpenStreetMap contributors',
          style: TextStyle(fontSize: 11, color: p.secondaryLabel),
        ),
      ),
    );
  }
}
