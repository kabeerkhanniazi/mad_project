/// S06 Exercise detail (template: DETAIL). Read about an exercise before
/// adding it. The picture flies in from the catalogue (Hero animation).
/// The record comes from the wger REST API by its id.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/spacing.dart';
import '../providers/exercises_providers.dart';
import '../../domain/entities/entities.dart';
import '../widgets/exercise_icon.dart';
import '../widgets/image_placeholder.dart';
import '../widgets/info_row.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/status_view.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(exerciseProvider(exerciseId));
    return AppPage(
      appBar: AppBar(title: const Text('Exercise detail')),
      body: async.when(
        loading: () => const LoadingView(label: 'Loading exercise'),
        error: (e, _) => Center(
          child: LoadErrorView(
            what: 'this exercise',
            error: e,
            onRetry: () => ref.invalidate(exerciseProvider(exerciseId)),
          ),
        ),
        data: (e) => e == null
            ? Center(
                child: StatusView(
                  icon: Icons.search_off,
                  title: 'Exercise not found',
                  actionLabel: 'Back to exercises',
                  onAction: () => context.go('/exercises'),
                ),
              )
            : _Detail(exercise: e),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = exercise;
    return ListView(
      padding: const EdgeInsets.all(Gap.m),
      children: [
        Text(e.name, style: theme.textTheme.headlineSmall),
        const SizedBox(height: Gap.m),
        Hero(
          tag: 'exercise-${e.id}',
          child: ImagePlaceholder(icon: e.icon, imageUrl: e.imageUrl),
        ),
        const SizedBox(height: Gap.m),
        InfoRow(label: 'Category', value: e.category),
        InfoRow(
          label: 'Muscles',
          value: e.muscles.isEmpty ? 'Not listed' : e.muscles.join(', '),
        ),
        InfoRow(
          label: 'Equipment',
          value: e.equipment.isEmpty ? 'Not listed' : e.equipment.join(', '),
        ),
        const SizedBox(height: Gap.m),
        Text(
          e.description.isEmpty
              ? 'No description is provided for this exercise.'
              : e.description,
        ),
        const SizedBox(height: Gap.m),
        Text('Source: ${e.source}', style: theme.textTheme.bodySmall),
        const SizedBox(height: Gap.m),
        PrimaryButton(
          key: const Key('add-to-workout'),
          label: 'Add to workout',
          onPressed: () {
            if (context.canPop()) {
              context.pop(e);
            } else {
              context.go(
                '/workouts/log?mode=live&add=${e.id}'
                '&name=${Uri.encodeQueryComponent(e.name)}',
              );
            }
          },
        ),
        const SizedBox(height: Gap.s),
        TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (dialog) => AlertDialog(
              scrollable: true,
              title: const Text('Exercise source'),
              content: Text('“${e.name}”. ${e.source}'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialog),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
          child: const Text('View source'),
        ),
      ],
    );
  }
}
