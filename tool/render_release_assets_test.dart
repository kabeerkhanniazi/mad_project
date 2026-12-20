// Renders Play Store release graphics using the app's own palette, rings
// widget and Inter font:
//   docs/release/icon-512.png
//   docs/release/feature-graphic-1024x500.png
// Run: flutter test tool/render_release_assets_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fitness_habit_tracker/app/palette.dart';
import 'package:fitness_habit_tracker/presentation/widgets/design/activity_rings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart' show loadFonts;

Future<void> _savePng(WidgetTester tester, GlobalKey key, String path) =>
    tester.runAsync(() async {
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File(path);
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });

List<RingValue> _brandRings() => const [
  RingValue(
    label: 'Active minutes',
    value: 45,
    goal: 45,
    color: Color(0xFFFA114F),
  ),
  RingValue(label: 'Steps', value: 7800, goal: 10000, color: Color(0xFF92E82A)),
  RingValue(label: 'Habits', value: 3, goal: 4, color: Color(0xFF1EEAEF)),
];

Widget _wrapDark(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'Inter',
    extensions: const [AppPalette.dark],
  ),
  home: MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: Scaffold(backgroundColor: Colors.transparent, body: child),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets('Render 512x512 store icon', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(512, 512);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final key = GlobalKey();
    await tester.pumpWidget(
      _wrapDark(
        RepaintBoundary(
          key: key,
          child: Container(
            width: 512,
            height: 512,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF142848), Color(0xFF0A101D)],
              ),
              borderRadius: BorderRadius.all(Radius.circular(104)),
            ),
            child: Center(
              child: ActivityRings(rings: _brandRings(), size: 332, stroke: 36),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _savePng(tester, key, 'docs/release/icon-512.png');
  });

  // The launcher's adaptive icon: the rings alone on a transparent 108 dp
  // square, inside the 66 dp circle every launcher shape keeps. The navy
  // background is a colour in android/app/src/main/res/values.
  testWidgets('Render the adaptive icon foreground', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(432, 432);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final key = GlobalKey();
    await tester.pumpWidget(
      _wrapDark(
        RepaintBoundary(
          key: key,
          child: SizedBox.square(
            dimension: 432,
            child: Center(
              child: ActivityRings(rings: _brandRings(), size: 236, stroke: 26),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _savePng(tester, key, 'build/icon-foreground-432.png');
  });

  testWidgets('Render 1024x500 feature graphic', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 500);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final key = GlobalKey();
    await tester.pumpWidget(
      _wrapDark(
        RepaintBoundary(
          key: key,
          child: Container(
            width: 1024,
            height: 500,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0B1424),
                  Color(0xFF11233F),
                  Color(0xFF0A101C),
                ],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 68, vertical: 56),
            child: Row(
              children: [
                ActivityRings(rings: _brandRings(), size: 280, stroke: 30),
                const SizedBox(width: 56),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fitness & Habit Tracker',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.12,
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Workouts, GPS runs, habits, Zero Luna watch\nand community — built offline-first.',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 22,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFFD0D8E8),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: const [
                          _FeaturePill(
                            label: 'GPS & OSM Maps',
                            dot: Color(0xFFFA114F),
                          ),
                          _FeaturePill(
                            label: 'Zero Luna BLE Watch',
                            dot: Color(0xFF92E82A),
                          ),
                          _FeaturePill(
                            label: 'Habits & Reminders',
                            dot: Color(0xFF1EEAEF),
                          ),
                          _FeaturePill(
                            label: 'Community',
                            dot: Color(0xFFFC4C02),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _savePng(tester, key, 'docs/release/feature-graphic-1024x500.png');
  });
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.label, required this.dot});
  final String label;
  final Color dot;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0x1FFFFFFF),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0x33FFFFFF)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}
