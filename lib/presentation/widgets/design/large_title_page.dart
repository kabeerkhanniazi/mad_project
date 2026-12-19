import 'package:material_ui/material_ui.dart';

import '../../../app/palette.dart';
import '../screen_body.dart';

/// A tab's root screen in the iOS style: a small line above a 32-point
/// title, then the content. The title scrolls away with the content.
class LargeTitlePage extends StatelessWidget {
  const LargeTitlePage({
    super.key,
    required this.title,
    required this.children,
    this.overline,
    this.trailing,
  });

  final String title;
  final List<Widget> children;

  /// A short line above the title, such as the date.
  final String? overline;

  /// A button at the top right, such as the profile picture.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = AppPalette.of(context);
    return AppPage(
      wide: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 48,
        titleSpacing: 16,
        title: overline == null
            ? null
            : Text(
                overline!,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: p.secondaryLabel,
                  letterSpacing: 0.4,
                ),
              ),
        actions: [
          if (trailing != null)
            Padding(padding: const EdgeInsets.only(right: 8), child: trailing),
        ],
      ),
      // A short page, so every section is built at once (no lazy list).
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                key: const Key('large-title'),
                style: theme.textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
