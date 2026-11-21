import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_flutter/widgets/smooth_scroll.dart';

void main() {
  late SmoothScrollController scroll;

  setUp(() => scroll = SmoothScrollController());
  tearDown(() => scroll.dispose());

  Future<void> show(WidgetTester tester, {bool reducedMotion = false}) =>
      tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(400, 600),
              disableAnimations: reducedMotion,
            ),
            child: ListView(
              controller: scroll,
              children: [
                for (var i = 0; i < 100; i++)
                  SizedBox(height: 50, child: Text('row $i')),
              ],
            ),
          ),
        ),
      );

  Future<void> wheel(
    WidgetTester tester,
    double dy, {
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  }) async {
    final pointer = TestPointer(1, kind);
    await tester.sendEventToBinding(pointer.hover(const Offset(200, 300)));
    await tester.sendEventToBinding(pointer.scroll(Offset(0, dy)));
  }

  testWidgets('a wheel notch glides instead of jumping', (tester) async {
    await show(tester);
    await wheel(tester, 100);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(scroll.offset, greaterThan(0));
    expect(scroll.offset, lessThan(100), reason: 'part way through the glide');
    await tester.pumpAndSettle();
    expect(scroll.offset, 100);
  });

  testWidgets('quick notches add up to one glide', (tester) async {
    await show(tester);
    await wheel(tester, 100);
    await tester.pump(const Duration(milliseconds: 50));
    await wheel(tester, 100);
    await tester.pump(const Duration(milliseconds: 50));
    await wheel(tester, 100);
    await tester.pumpAndSettle();
    expect(scroll.offset, 300);
  });

  testWidgets('a trackpad step moves at once, as before', (tester) async {
    await show(tester);
    await wheel(tester, 12, kind: PointerDeviceKind.trackpad);
    await tester.pump();
    expect(scroll.offset, 12);
  });

  testWidgets('stops at the end of the page', (tester) async {
    await show(tester);
    scroll.jumpTo(scroll.position.maxScrollExtent - 30);
    await wheel(tester, 100);
    await tester.pumpAndSettle();
    expect(scroll.offset, scroll.position.maxScrollExtent);
  });

  testWidgets('jumps for anyone who asked for less motion', (tester) async {
    await show(tester, reducedMotion: true);
    await wheel(tester, 100);
    await tester.pump();
    expect(scroll.offset, 100);
  });
}
