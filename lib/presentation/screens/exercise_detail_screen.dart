/// S06 Exercise detail (template: DETAIL). Read about an exercise before
/// adding it. The picture flies in from the catalogue (Hero animation).
library;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/spacing.dart';
import '../../data/sample_data.dart';
import '../widgets/image_placeholder.dart';
import '../widgets/info_row.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';
import '../widgets/status_view.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final e = exerciseById(exerciseId);
    return AppPage(
      appBar: AppBar(title: const Text('Exercise detail')),
      body: e == null
          ? Center(
              child: StatusView(
                icon: Icons.search_off,
                title: 'Exercise not found',
                actionLabel: 'Back to exercises',
                onAction: () => context.go('/exercises'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(Gap.m),
              children: [
                Text(e.name, style: theme.textTheme.headlineSmall),
                const SizedBox(height: Gap.m),
                Hero(
                  tag: 'exercise-${e.id}',
                  child: ImagePlaceholder(icon: e.icon),
                ),
                const SizedBox(height: Gap.m),
                InfoRow(label: 'Category', value: e.category),
                InfoRow(label: 'Muscles', value: e.muscles.join(', ')),
                InfoRow(label: 'Equipment', value: e.equipment.join(', ')),
                const SizedBox(height: Gap.m),
                Text(
                  e.description.isEmpty
                      ? 'No description is provided for this exercise.'
                      : e.description,
                ),
                const SizedBox(height: Gap.m),
                Text(
                  'Source: built-in exercise catalogue.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: Gap.m),
                PrimaryButton(
                  key: const Key('add-to-workout'),
                  label: 'Add to workout',
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop(e);
                    } else {
                      context.go('/workouts/log?mode=live&add=${e.id}');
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
                      content: Text(
                        '“${e.name}” is a built-in example for the CS 442 lab.',
                      ),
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
            ),
    );
  }
}
