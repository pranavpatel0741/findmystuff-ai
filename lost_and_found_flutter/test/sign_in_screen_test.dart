import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/sign_in_screen.dart';

import 'support/fakes.dart';

UserProfile _ada() => UserProfile(
  authUserId: signedIn.authUserId,
  name: 'Ada Lovelace',
  city: 'Boston',
  state: 'MA',
  country: 'USA',
);

/// The sign-in wall in front of every signed-in page: the demo's form,
/// then, for a new account, its name and address.
void main() {
  late FakeServer server;

  setUp(() async => server = await fakeServer());

  Future<void> open(WidgetTester tester, {Size? size}) => showPage(
    tester,
    const SignInScreen(child: Text('the signed-in page')),
    size: size ?? const Size(1200, 1600),
    stillBackground: true,
  );

  Future<void> signIn(WidgetTester tester) async {
    server.answers['emailIdp.login'] = (_) => signedIn;
    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      ' ada@example.edu ',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Password'),
      'test-only',
    );
    // The form checks the email once typing stops.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('signed out, shows the form instead of the page', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.text('the signed-in page'), findsNothing);
  });

  testWidgets('signed in already, shows the page at once', (tester) async {
    await server.signIn();
    await open(tester);
    expect(find.text('the signed-in page'), findsOneWidget);
  });

  testWidgets('signing in goes on to the page', (tester) async {
    server.answers['userProfile.getMyProfile'] = (_) => _ada();
    await open(tester);
    await signIn(tester);

    expect(server.callsTo('emailIdp.login'), [
      {'email': 'ada@example.edu', 'password': 'test-only'},
    ]);
    expect(server.callsTo('userProfile.getMyProfile'), hasLength(1));
    expect(find.text('the signed-in page'), findsOneWidget);
  });

  testWidgets('a profile that can’t be read doesn’t stop sign-in', (
    tester,
  ) async {
    await open(tester);
    await signIn(tester);
    expect(find.text('the signed-in page'), findsOneWidget);
  });

  testWidgets('signing out elsewhere shows the form again', (tester) async {
    await server.signIn();
    await open(tester);
    await server.signOut();
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('with no connection, says to check it', (tester) async {
    await open(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Email'),
      'ada@example.edu',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text('Couldn’t sign in. Check your connection and try again.'),
      findsOneWidget,
    );
    // The form can be tried again a second later.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('the signed-in page'), findsNothing);
  });

  testWidgets('Back to Home goes to the landing page', (tester) async {
    await open(tester);
    await press(tester, find.text('Back to Home'));
    expect(find.text('at /'), findsOneWidget);
  });

  testWidgets('on a phone, Back to Home scrolls with the form', (
    tester,
  ) async {
    // Just under a tablet: the test font's glyphs are a full em wide.
    await open(tester, size: const Size(590, 1400));
    expect(
      tester.getTopLeft(find.text('Back to Home')).dy,
      lessThan(tester.getTopLeft(find.text('Welcome Back')).dy),
    );
    expect(
      find.ancestor(
        of: find.text('Back to Home'),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );
  });

  group('a new account', () {
    Future<void> start(WidgetTester tester) async {
      server.answers['userProfile.getMyProfile'] = (_) => null;
      await open(tester);
      await signIn(tester);
      expect(find.text('Complete Profile'), findsOneWidget);
      expect(find.text('the signed-in page'), findsNothing);
    }

    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(
        find.widgetWithText(TextField, 'Full Name'),
        ' Ada Lovelace ',
      );
      await tester.enterText(find.widgetWithText(TextField, 'City'), 'Boston');
      await tester.enterText(find.widgetWithText(TextField, 'State'), 'MA');
      await tester.enterText(find.widgetWithText(TextField, 'Country'), 'USA');
    }

    testWidgets('gives its details, then goes home', (tester) async {
      server.answers['userProfile.upsertMyProfile'] = (_) => _ada();
      await start(tester);
      await fill(tester);
      await press(tester, find.text('Save & Continue'));

      expect(server.callsTo('userProfile.upsertMyProfile'), [
        {
          'name': 'Ada Lovelace',
          'fullAddress': '',
          'city': 'Boston',
          'state': 'MA',
          'country': 'USA',
        },
      ]);
      expect(find.text('at /dashboard'), findsOneWidget);
    });

    testWidgets('is told when its details didn’t save', (tester) async {
      await start(tester);
      await fill(tester);
      await press(tester, find.text('Save & Continue'));
      expect(
        find.text('Couldn’t save your details. Try again.'),
        findsOneWidget,
      );
      expect(find.text('Complete Profile'), findsOneWidget);
    });

    testWidgets('picks its address from suggestions', (tester) async {
      server.answers['googlePlaces.search'] = (_) => [
        GooglePlacePrediction(
          description: '360 Huntington Ave, Boston, MA, USA',
          placeId: 'place-2',
        ),
      ];
      server.answers['googlePlaces.getDetails'] = (_) => GooglePlaceDetails(
        formattedAddress: '360 Huntington Ave, Boston, MA 02115, USA',
        city: 'Boston',
        state: 'MA',
        country: 'USA',
      );
      await start(tester);

      await tester.enterText(
        find.widgetWithText(TextField, 'Address'),
        '360 Hunt',
      );
      await tester.pumpAndSettle();
      expect(server.callsTo('googlePlaces.search').last, {
        'input': '360 Hunt',
      });
      await tester.tap(find.text('360 Huntington Ave, Boston, MA, USA'));
      await tester.pumpAndSettle();

      expect(server.callsTo('googlePlaces.getDetails'), [
        {'placeId': 'place-2'},
      ]);
      expect(find.text('Location Details'), findsOneWidget);
      expect(find.text('Boston, MA, USA'), findsOneWidget);

      // Edit brings the fields back, filled in.
      CrossFadeState shown() => tester
          .widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade))
          .crossFadeState;
      expect(shown(), CrossFadeState.showFirst);
      await press(tester, find.byTooltip('Edit Details'));
      expect(shown(), CrossFadeState.showSecond);
      expect(find.widgetWithText(TextField, 'Boston'), findsOneWidget);
    });
  });
}
