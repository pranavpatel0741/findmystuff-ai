import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_flutter/widgets/particle_network_bg.dart';

void main() {
  late ScrollController scroll;

  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  Widget page({bool reducedMotion = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(800, 600),
        disableAnimations: reducedMotion,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: ParticleNetworkBackground(scrollController: scroll),
            ),
            ListView(
              controller: scroll,
              children: [for (var i = 0; i < 40; i++) Text('row $i')],
            ),
          ],
        ),
      ),
    ),
  );

  bool moving(WidgetTester tester) => tester.binding.transientCallbackCount > 0;

  testWidgets('drifts while the page is at rest', (tester) async {
    await tester.pumpWidget(page());
    await tester.pump(const Duration(milliseconds: 16));
    expect(moving(tester), isTrue);
  });

  testWidgets('holds still while the page scrolls, then drifts again', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    await tester.pump(const Duration(milliseconds: 16));

    scroll.jumpTo(200);
    await tester.pump(const Duration(milliseconds: 16));
    expect(moving(tester), isFalse, reason: 'still while scrolling');

    await tester.pump(const Duration(milliseconds: 350));
    expect(moving(tester), isTrue, reason: 'moves again once settled');
  });

  testWidgets('stays still for anyone who asked for less motion', (
    tester,
  ) async {
    await tester.pumpWidget(page(reducedMotion: true));
    await tester.pump(const Duration(milliseconds: 16));
    expect(moving(tester), isFalse);
  });

  testWidgets('moving repaints the dots without rebuilding any widget', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    CustomPaint network() => tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(ParticleNetworkBackground),
        matching: find.byType(CustomPaint),
      ),
    );
    final before = network();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(identical(network(), before), isTrue);
  });
}
