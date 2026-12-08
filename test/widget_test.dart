// Widget tests run your UI in a fake screen, no phone or emulator needed.
// Run them with:  flutter test
// GitHub Actions runs them on every push (.github/workflows/flutter.yml).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_designs/designs/registry.g.dart';
import 'package:flutter_ui_designs/main.dart';
import 'package:flutter_ui_designs/showcase/phone_frame.dart';

void main() {
  // Set the fake screen size (physical pixels ÷ pixel ratio = logical size).
  void useScreen(WidgetTester tester, Size logical) {
    tester.view.physicalSize = logical * 3;
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset); // undo after each test
  }

  Widget open(String title) =>
      MaterialApp(home: Builder(builder: designs.firstWhere((d) => d.title == title).builder));

  test('registry finds every design folder', () {
    expect(designs.length, greaterThanOrEqualTo(7));
    // Sorted by `order`: the 3D designs come first.
    expect(designs.first.title, 'Orbit');
  });

  testWidgets('Phone width shows the gallery list', (tester) async {
    useScreen(tester, const Size(390, 844));
    await tester.pumpWidget(const TechyzncodeUiApp());
    expect(find.text('Flutter UI\nDesigns'), findsOneWidget);
    for (final d in designs) {
      await tester.scrollUntilVisible(find.text(d.title), 200);
      expect(find.text(d.title), findsOneWidget);
    }
  });

  testWidgets('Laptop width shows the 3D phone showcase', (tester) async {
    useScreen(tester, const Size(1440, 900));
    await tester.pumpWidget(const TechyzncodeUiApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PhoneFrame), findsOneWidget);

    // Pick another design: the phone flips to it.
    // Scroll the sidebar so the tile is on screen, then tap it.
    await tester.ensureVisible(find.text('Ledger'));
    await tester.pump();
    await tester.tap(find.text('Ledger'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Wallet'), findsOneWidget);
  });

  // Every design must render on a phone without overflow or exceptions.
  for (final d in designs) {
    testWidgets('${d.title} renders on a phone', (tester) async {
      useScreen(tester, const Size(390, 844));
      await tester.pumpWidget(open(d.title));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(Scaffold), findsWidgets);
    });
  }

  testWidgets('Quest: tapping a habit adds XP', (tester) async {
    useScreen(tester, const Size(390, 844));
    await tester.pumpWidget(open('Quest'));
    expect(find.text('1/5 done'), findsOneWidget);
    await tester.tap(find.text('Read 20 pages'));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('2/5 done'), findsOneWidget);
  });

  testWidgets('Glass: empty login shows validation errors', (tester) async {
    useScreen(tester, const Size(390, 844));
    await tester.pumpWidget(open('Glass'));
    await tester.tap(find.text('Log in'));
    await tester.pump();
    expect(find.text('Enter your email'), findsOneWidget);
  });

  testWidgets('Cube: Next turns the cube to page 2', (tester) async {
    useScreen(tester, const Size(390, 844));
    await tester.pumpWidget(open('Cube'));
    await tester.tap(find.text('Next'));
    await tester.pump(); // animation starts on this frame
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Code with AI'), findsOneWidget);
  });

  testWidgets('Holo: tapping flips the card', (tester) async {
    useScreen(tester, const Size(390, 844));
    await tester.pumpWidget(open('Holo'));
    expect(find.text('PRO'), findsOneWidget);
    await tester.tap(find.text('PRO'));
    await tester.pump(); // animation starts on this frame
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Member since 2026 · techyzncode.com'), findsOneWidget);
  });
}
