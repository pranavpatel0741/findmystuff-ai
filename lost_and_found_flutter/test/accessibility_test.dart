import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lost_and_found_flutter/screens/interactive_landing_page.dart';
import 'package:lost_and_found_flutter/widgets/base64_image.dart';
import 'package:lost_and_found_flutter/widgets/photo_capture_widget.dart';

/// A 1x1 PNG.
const _png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

/// What a screen reader and a keyboard get: photos say what they show,
/// and small controls have a target a finger can hit.
void main() {
  testWidgets('a base64 photo says what it shows', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Base64Image(_png, semanticLabel: 'Photo 2 of 3'),
      ),
    );
    expect(find.bySemanticsLabel('Photo 2 of 3'), findsOneWidget);
    semantics.dispose();
  });

  group('a photo just taken', () {
    late List<XFile> changed;

    Future<void> open(WidgetTester tester) async {
      changed = [];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: PhotoCaptureWidget(
                maxPhotos: 1,
                initialPhotos: [
                  XFile.fromData(base64Decode(_png), name: 'a.png'),
                ],
                onPhotosChanged: (photos) => changed = photos,
              ),
            ),
          ),
        ),
      );
      // The preview's bytes are read before it shows.
      await tester.pump();
    }

    testWidgets('is described, and its remove button is named', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      expect(find.bySemanticsLabel('Your photo of the item'), findsOneWidget);
      expect(find.byTooltip('Remove the photo'), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('can be removed by a tap beside the small button', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      final remove = find.byType(IconButton);
      expect(tester.getSize(remove), const Size(48, 48));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      // Outside the 32-point dot, inside the 48-point target.
      await tester.tapAt(tester.getTopLeft(remove) + const Offset(3, 3));
      await tester.pump();
      expect(changed, isEmpty);
      expect(find.byTooltip('Remove the photo'), findsNothing);
      semantics.dispose();
    });
  });

  testWidgets('the landing page dots are buttons a keyboard can use', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const InteractiveLandingPage()),
      ],
    );
    // The background moves without end, so frames are pumped by hand; the
    // top bar and footer can't fit the test font, so their errors are
    // dropped (as in layout_test.dart).
    Future<void> frames(int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        tester.takeException();
      }
    }

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await frames(3);

    final last = find.bySemanticsLabel('Go to section 4 of 4');
    expect(tester.getSize(last), const Size(48, 48));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Go to section 1 of 4')),
      containsSemantics(isButton: true, isSelected: true, isFocusable: true),
    );
    expect(tester.getSemantics(last), containsSemantics(isSelected: false));

    // Tab to the last dot, then press Enter: the page goes to that section.
    final dot = tester.element(last);
    bool focused() {
      var inside = false;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
        inside = e == dot;
        return !inside;
      });
      return inside;
    }

    for (var i = 0; i < 80 && !focused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await frames(1);
    }
    expect(focused(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await frames(15);
    expect(tester.getSemantics(last), containsSemantics(isSelected: true));
    semantics.dispose();
  });
}
