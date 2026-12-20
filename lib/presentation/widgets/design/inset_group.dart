import 'package:material_ui/material_ui.dart';

import '../../../app/palette.dart';

/// Rows on one rounded card with hairlines between them (iOS "inset
/// grouped" lists).
class InsetGroup extends StatelessWidget {
  const InsetGroup({super.key, required this.children, this.indent = 16});

  final List<Widget> children;

  /// Where the hairline starts, so it lines up with the row text.
  final double indent;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(
                height: 0.5,
                thickness: 0.5,
                indent: indent,
                color: p.separator,
              ),
          ],
        ],
      ),
    );
  }
}

/// A section heading above a card, with an optional note on the right.
class GroupHeader extends StatelessWidget {
  const GroupHeader(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 24, 0, 10),
    // One text baseline for the title and the note or button beside it.
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
