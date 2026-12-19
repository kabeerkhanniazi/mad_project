/// The colours from the approved mockups (final_task/design), as a theme
/// extension so every widget reads the right value in light and dark.
library;

import 'package:material_ui/material_ui.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.card,
    required this.fill,
    required this.selectedSegment,
    required this.label,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.separator,
    required this.tint,
    required this.tintFill,
    required this.tintSoft,
    required this.tabBar,
    required this.active,
    required this.activeText,
    required this.steps,
    required this.stepsText,
    required this.habits,
    required this.habitsText,
    required this.onHabits,
    required this.heart,
    required this.pressure,
    required this.community,
    required this.gold,
    required this.good,
    required this.onGood,
    required this.goodBackground,
    required this.ringTrack,
  });

  final Color background, card, fill, selectedSegment;
  final Color label, secondaryLabel, tertiaryLabel, separator;
  final Color tint, tintFill, tintSoft, tabBar;

  /// Ring colours, and darker versions that pass contrast as text.
  final Color active, activeText, steps, stepsText, habits, habitsText;
  final Color onHabits, heart, pressure, community, gold;
  final Color good, onGood, goodBackground;

  /// How strong the empty part of a ring is.
  final double ringTrack;

  static const light = AppPalette(
    background: Color(0xFFF2F2F7),
    card: Color(0xFFFFFFFF),
    fill: Color(0xFFEBEBF0),
    selectedSegment: Color(0xFFFFFFFF),
    label: Color(0xFF000000),
    secondaryLabel: Color(0xFF6C6C70),
    tertiaryLabel: Color(0xFF8E8E93),
    separator: Color(0xFFC6C6C8),
    tint: Color(0xFF0064D2),
    tintFill: Color(0xFF0064D2),
    tintSoft: Color(0xFFE1EDFB),
    tabBar: Color(0xFFF8F8FA),
    active: Color(0xFFFA114F),
    activeText: Color(0xFFC8003A),
    steps: Color(0xFF5BC800),
    stepsText: Color(0xFF3A7D00),
    habits: Color(0xFF00B4CC),
    habitsText: Color(0xFF00758A),
    onHabits: Color(0xFFFFFFFF),
    heart: Color(0xFFE0284C),
    pressure: Color(0xFFAF52DE),
    community: Color(0xFFFC4C02),
    gold: Color(0xFFFFC23D),
    good: Color(0xFF248A3D),
    onGood: Color(0xFFFFFFFF),
    goodBackground: Color(0xFFE3F5E7),
    ringTrack: 0.2,
  );

  static const dark = AppPalette(
    background: Color(0xFF000000),
    card: Color(0xFF1C1C1E),
    fill: Color(0xFF2C2C2E),
    selectedSegment: Color(0xFF636366),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0xFF98989F),
    tertiaryLabel: Color(0xFF8E8E93),
    separator: Color(0xFF38383A),
    // Accessibility fix: the mockup's #0A84FF reaches only about 4:1 on the
    // dark button fills, below the 4.5:1 Flutter's contrast check asks for.
    // #409CFF is iOS's high-contrast blue and passes on every dark surface.
    tint: Color(0xFF409CFF),
    tintFill: Color(0xFF0A6CDB),
    tintSoft: Color(0xFF0E2A4A),
    tabBar: Color(0xFF121214),
    active: Color(0xFFFA114F),
    activeText: Color(0xFFFF3B6B),
    steps: Color(0xFF92E82A),
    stepsText: Color(0xFF92E82A),
    habits: Color(0xFF1EEAEF),
    habitsText: Color(0xFF1EEAEF),
    onHabits: Color(0xFF000000),
    heart: Color(0xFFFF375F),
    pressure: Color(0xFFBF5AF2),
    community: Color(0xFFFC4C02),
    gold: Color(0xFFFFC23D),
    good: Color(0xFF30D158),
    onGood: Color(0xFF000000),
    goodBackground: Color(0xFF12301B),
    ringTrack: 0.28,
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: c(background, other.background),
      card: c(card, other.card),
      fill: c(fill, other.fill),
      selectedSegment: c(selectedSegment, other.selectedSegment),
      label: c(label, other.label),
      secondaryLabel: c(secondaryLabel, other.secondaryLabel),
      tertiaryLabel: c(tertiaryLabel, other.tertiaryLabel),
      separator: c(separator, other.separator),
      tint: c(tint, other.tint),
      tintFill: c(tintFill, other.tintFill),
      tintSoft: c(tintSoft, other.tintSoft),
      tabBar: c(tabBar, other.tabBar),
      active: c(active, other.active),
      activeText: c(activeText, other.activeText),
      steps: c(steps, other.steps),
      stepsText: c(stepsText, other.stepsText),
      habits: c(habits, other.habits),
      habitsText: c(habitsText, other.habitsText),
      onHabits: c(onHabits, other.onHabits),
      heart: c(heart, other.heart),
      pressure: c(pressure, other.pressure),
      community: c(community, other.community),
      gold: c(gold, other.gold),
      good: c(good, other.good),
      onGood: c(onGood, other.onGood),
      goodBackground: c(goodBackground, other.goodBackground),
      ringTrack: ringTrack + (other.ringTrack - ringTrack) * t,
    );
  }
}
