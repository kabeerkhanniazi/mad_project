import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fitness_habit_tracker/app/router.dart';
import 'package:fitness_habit_tracker/main.dart';

Future<void> loadFonts() async {
  final path =
      "${Platform.environment['FLUTTER_ROOT']!}/bin/cache/artifacts/material_fonts";
  for (final entry in {
    'Roboto': ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf'],
    'MaterialIcons': ['MaterialIcons-Regular.otf'],
  }.entries) {
    final loader = FontLoader(entry.key);
    for (final name in entry.value) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(File('$path/$name').readAsBytesSync()),
        ),
      );
    }
    await loader.load();
  }
}

class LabApp {
  LabApp(this.tester, this.state, this.router);
  final WidgetTester tester;
  final ProviderContainer state;
  final GoRouter router;

  static Future<LabApp> open(
    WidgetTester tester,
    String path, {
    double width = 600,
    double height = 900,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final container = ProviderContainer();
    final router = createRouter(initial: path);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MyApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(() {
      router.dispose();
      container.dispose();
    });
    return LabApp(tester, container, router);
  }

  Future<void> go(String path) async {
    router.go(path);
    await tester.pumpAndSettle();
  }

  Future<void> back() async {
    router.pop();
    await tester.pumpAndSettle();
  }

  Future<void> see(Finder f) async {
    if (f.evaluate().isEmpty) {
      final scroll = find
          .byWidgetPredicate(
            (w) =>
                w is Scrollable &&
                (w.axisDirection == AxisDirection.down ||
                    w.axisDirection == AxisDirection.up),
          )
          .first;
      tester.state<ScrollableState>(scroll).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        f,
        320,
        scrollable: scroll,
        maxScrolls: 70,
      );
    }
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder f) async {
    await see(f);
    await tester.tap(f.first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> textTap(String s) => tap(find.text(s));
  Future<void> tip(String s) => tap(find.byTooltip(s));
  Future<void> key(String s) => tap(find.byKey(Key(s)));
  Finder field(String label) => find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.labelText == label,
  );
  Future<void> type(Finder f, String text) async {
    await see(f);
    await tester.enterText(f.first, text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }
}
