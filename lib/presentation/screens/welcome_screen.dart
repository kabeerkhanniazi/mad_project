/// Welcome (template: centred column). Logo, title, one button.
library;

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/spacing.dart';
import '../widgets/disclaimer_text.dart';
import '../widgets/primary_button.dart';
import '../widgets/screen_body.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppPage(
      appBar: AppBar(title: const Text("Welcome")),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Gap.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(Gap.l),
                      child: Icon(
                        Icons.fitness_center,
                        size: 56,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Gap.l),
                Text(
                  'Fitness and Habit Tracker',
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: Gap.s),
                const Text(
                  'Log workouts, reach a daily step goal, keep your habits '
                  'going and review your week.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Gap.l),
                PrimaryButton(
                  label: 'Get started',
                  onPressed: () => context.push('/login?mode=create'),
                ),
                const SizedBox(height: Gap.s),
                TextButton(
                  onPressed: () => context.push('/login'),
                  child: const Text('I already have an account'),
                ),
                const SizedBox(height: Gap.l),
                const DisclaimerText(textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
