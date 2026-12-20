import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/palette.dart';
import '../../core/utils/format.dart';
import '../../domain/entities/entities.dart';
import '../providers/activities_providers.dart';
import '../widgets/activity_card.dart';
import '../widgets/app_shell.dart';
import '../widgets/design/metric_tile.dart';
import '../widgets/post_card.dart';
import '../widgets/route_map.dart';
import '../widgets/screen_body.dart';
import '../widgets/status_view.dart';

/// One recorded activity: the route on the map and its numbers.
class ActivityDetailScreen extends ConsumerWidget {
  const ActivityDetailScreen({super.key, required this.id});
  final String id;

  Future<void> _delete(BuildContext context, WidgetRef ref, Activity a) async {
    final ok = await confirm(
      context,
      title: 'Delete activity?',
      message: 'Remove "${a.title}" and its route?',
      action: 'Delete',
    );
    if (!ok || !context.mounted) return;
    final repository = ref.read(activitiesRepositoryProvider);
    backOr(context, '/home');
    await repository.remove(a.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    final async = ref.watch(activitiesProvider);
    final a = async.valueOrNull?.where((x) => x.id == id).firstOrNull;
    if (a == null) {
      return AppPage(
        appBar: AppBar(title: const Text('Activity')),
        body: async.isLoading
            ? const LoadingView(label: 'Loading activity')
            : StatusView(
                icon: Icons.route,
                title: 'Activity not found',
                message: 'It may have been deleted.',
                actionLabel: 'Back',
                onAction: () => backOr(context, '/home'),
              ),
      );
    }
    final start = a.startedAt;
    return AppPage(
      appBar: AppBar(
        title: Text(a.title),
        actions: [
          IconButton(
            tooltip: 'Share to Community',
            icon: const Icon(Icons.ios_share),
            onPressed: () => showComposer(context, activity: a),
          ),
          IconButton(
            tooltip: 'Delete activity',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref, a),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Icon(a.type.icon, color: p.community),
              const SizedBox(width: 8),
              Text(
                '${a.type.label} · ${dayLabel(a.daysAgo)} at '
                '${formatMinutes(start.hour * 60 + start.minute)}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 280,
              child: a.route.length > 1
                  ? Stack(
                      children: [
                        Positioned.fill(
                          child: RouteMap(route: a.route, fitRoute: true),
                        ),
                        const Positioned(
                          right: 8,
                          bottom: 8,
                          child: MapCredit(),
                        ),
                      ],
                    )
                  : ColoredBox(
                      color: p.fill,
                      child: Center(
                        child: Text(
                          'No route recorded',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.straighten,
                    color: p.community,
                    title: 'Distance',
                    value: formatKm(a.distanceMeters),
                    unit: 'km',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.speed,
                    color: p.community,
                    title: 'Pace',
                    value: formatPace(a.paceSeconds),
                    unit: '/km',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: MetricTile(
                    icon: Icons.timer_outlined,
                    color: p.active,
                    title: 'Moving time',
                    value: formatElapsed(Duration(seconds: a.movingSeconds)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricTile(
                    icon: Icons.favorite,
                    color: p.heart,
                    title: 'Heart rate',
                    value: a.averageHeartRate?.toString() ?? '--',
                    unit: 'bpm',
                    caption: a.averageHeartRate == null
                        ? 'Wear your Luna to record it'
                        : 'Average, max ${a.maxHeartRate}',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
