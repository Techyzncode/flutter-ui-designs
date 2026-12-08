// Widget tests run your UI in a fake screen, no phone or emulator needed.
// Run them with:  flutter test
// GitHub Actions runs them on every push (.github/workflows/flutter.yml).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_designs/gallery/gallery_screen.dart';
import 'package:flutter_ui_designs/main.dart';

void main() {
  // Use a phone-sized screen (iPhone 14: 390 x 844 logical pixels).
  // The default test screen is 800 x 600, which is not how people see the app.
  void usePhoneScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    // Undo the change after each test so tests don't affect each other.
    addTearDown(tester.view.reset);
  }

  testWidgets('Gallery shows the title and every design', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(const TechyzncodeUiApp()); // build the app

    expect(find.text('Flutter UI\nDesigns'), findsOneWidget);
    for (final design in designs) {
      // scrollUntilVisible scrolls the list until the card is on screen.
      await tester.scrollUntilVisible(find.text(design.title), 200);
      expect(find.text(design.title), findsOneWidget);
    }
  });

  // One test per design: open it and make sure it renders without errors
  // (an overflow or exception anywhere would fail the test).
  for (final design in designs) {
    testWidgets('${design.title} screen opens', (tester) async {
      usePhoneScreen(tester);
      await tester.pumpWidget(MaterialApp(home: Builder(builder: design.builder)));
      // pump(duration) advances the clock so entry animations finish.
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Scaffold), findsWidgets);
    });
  }

  testWidgets('Quest: tapping a habit adds XP', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(MaterialApp(home: Builder(builder: designs[1].builder)));

    expect(find.text('1/5 done'), findsOneWidget);
    await tester.tap(find.text('Read 20 pages'));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('2/5 done'), findsOneWidget);
  });

  testWidgets('Glass: empty login shows validation errors', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(MaterialApp(home: Builder(builder: designs[3].builder)));

    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('At least 6 characters'), findsOneWidget);
  });
}
