import 'package:material_ui/material_ui.dart';

import '../../app/spacing.dart';

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.appBar,
    required this.body,
    this.wide = false,
    this.floatingActionButton,
  });
  final PreferredSizeWidget appBar;
  final Widget body;
  final bool wide;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: appBar,
    floatingActionButton: floatingActionButton,
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 1152 : 600),
          child: body,
        ),
      ),
    ),
  );
}

/// Rows adopt the height of their tallest card, so long titles and scaled
/// text can wrap without a fixed grid-cell height.
class ResponsiveCards extends StatelessWidget {
  const ResponsiveCards({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final viewport = MediaQuery.sizeOf(context).width;
      final columns = viewport >= 900
          ? 3
          : viewport >= 600
          ? 2
          : 1;
      final width = (box.maxWidth - Gap.m * (columns - 1)) / columns;
      return Wrap(
        spacing: Gap.m,
        runSpacing: Gap.s,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
