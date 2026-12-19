import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/utils/format.dart';
import '../../app/spacing.dart';

typedef StepBar = ({String label, int? steps});

List<StepBar> weekBars(int? Function(int) read) => [
  for (int i = today().weekday - 1; i >= 0; i--)
    (label: weekdayShort[dateDaysAgo(i).weekday - 1], steps: read(i)),
];
List<StepBar> monthBars(int? Function(int) read) => [
  for (int i = today().day - 1; i >= 0; i--)
    (label: '${dateDaysAgo(i).day}', steps: read(i)),
];

class StepBarChart extends StatelessWidget {
  const StepBarChart({super.key, required this.bars, required this.goal});
  final List<StepBar> bars;
  final int goal;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ceiling = bars.fold(goal, (m, b) => math.max(m, b.steps ?? 0)) * 1.12;
    return Semantics(
      label: bars
          .map((b) => '${b.label}: ${b.steps ?? "untracked"}')
          .join(', '),
      child: Column(
        children: [
          SizedBox(
            height: 144,
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final b in bars)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: (b.steps ?? 0) / ceiling,
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: 40),
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 144 * goal / ceiling,
                  child: Divider(height: 1, color: scheme.outline),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.s),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(bars.first.label),
              if (bars.length > 1) Text(bars.last.label),
            ],
          ),
        ],
      ),
    );
  }
}
