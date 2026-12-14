import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/profile_page.dart';

import 'support/fakes.dart';

UserProfile _ada({String? fullAddress = '360 Huntington Ave'}) => UserProfile(
  authUserId: signedIn.authUserId,
  name: 'Ada Lovelace',
  fullAddress: fullAddress,
  city: 'Boston',
  state: 'MA',
  country: 'USA',
);

/// The profile: who you are and where, changed in place, with the address
/// filled in from Google Places.
void main() {
  group('initials', () {
    test('the first letter of the first two names', () {
      expect(initialsOf('Ada Lovelace'), 'AL');
      expect(initialsOf('  grace   brewster hopper '), 'GB');
    });

    test('one name gives one letter, none gives U', () {
      expect(initialsOf('Plato'), 'P');
      expect(initialsOf('   '), 'U');
    });
  });

  group('the role line', () {
    test('says what the account may do', () {
      expect(
        roleLine((staff: true, desk: 'Snell Library desk')),
        'Desk staff · Snell Library desk',
      );
      expect(roleLine((staff: true, desk: null)), 'Staff · no desk yet');
      expect(roleLine((staff: false, desk: null)), 'Student');
    });
  });

  late FakeServer server;

  setUp(() async {
    server = await fakeServer();
    await server.signIn();
  });

  Future<void> open(WidgetTester tester, {UserProfile? profile}) async {
    server.answers['userProfile.getMyProfile'] = (_) => profile;
    await showPage(tester, const ProfilePage(), size: const Size(900, 1600));
  }

  Future<void> press(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('shows the name, its initials and the address', (
    tester,
  ) async {
    await open(tester, profile: _ada());
    expect(find.text('My profile'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('AL'), findsOneWidget);
    expect(find.text('360 Huntington Ave'), findsOneWidget);
  });

  testWidgets('without a street, shows the city, state and country', (
    tester,
  ) async {
    await open(tester, profile: _ada(fullAddress: null));
    expect(find.text('Boston, MA, USA'), findsOneWidget);
  });

  testWidgets('a missing profile asks for the details', (tester) async {
    await open(tester);
    expect(find.text('Profile not found.'), findsOneWidget);
  });

  testWidgets('one that won’t load can be tried again', (tester) async {
    await showPage(tester, const ProfilePage(), size: const Size(900, 1600));
    expect(find.text('Failed to load profile.'), findsOneWidget);

    server.answers['userProfile.getMyProfile'] = (_) => _ada();
    await press(tester, find.text('Retry'));
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(server.callsTo('userProfile.getMyProfile'), hasLength(2));
  });

  testWidgets('Refresh asks for it again', (tester) async {
    await open(tester, profile: _ada());
    await press(tester, find.byTooltip('Refresh'));
    expect(server.callsTo('userProfile.getMyProfile'), hasLength(2));
  });

  testWidgets('the campus assistant is a tap away', (tester) async {
    await open(tester, profile: _ada());
    await press(tester, find.text('Campus assistant'));
    expect(find.text('at /assistants'), findsOneWidget);
  });

  group('editing', () {
    Future<void> edit(WidgetTester tester) async {
      await open(tester, profile: _ada());
      await press(tester, find.text('Edit Profile'));
    }

    testWidgets('starts from what is saved', (tester) async {
      await edit(tester);
      expect(find.widgetWithText(TextField, 'Ada Lovelace'), findsOneWidget);
      expect(
        find.widgetWithText(TextField, '360 Huntington Ave'),
        findsOneWidget,
      );
      expect(find.text('Boston, MA, USA'), findsOneWidget);
      expect(find.text('Location Details'), findsOneWidget);
    });

    testWidgets('saves the new details, then shows them', (tester) async {
      server.answers['userProfile.upsertMyProfile'] = (args) => _ada();
      await edit(tester);

      await tester.enterText(
        find.widgetWithText(TextField, 'Ada Lovelace'),
        '  Ada King  ',
      );
      // The address cleared: none is sent.
      await tester.enterText(
        find.widgetWithText(TextField, '360 Huntington Ave'),
        '',
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'City'), 'London');
      await press(tester, find.text('Save Changes'));

      expect(server.callsTo('userProfile.upsertMyProfile'), [
        {
          'name': 'Ada King',
          'fullAddress': null,
          'city': 'London',
          'state': 'MA',
          'country': 'USA',
        },
      ]);
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(server.callsTo('userProfile.getMyProfile'), hasLength(2));
    });

    testWidgets('needs a name, city, state and country', (tester) async {
      await edit(tester);
      await tester.enterText(
        find.widgetWithText(TextField, 'Ada Lovelace'),
        '',
      );
      await press(tester, find.byTooltip('Save'));
      expect(
        find.text('Please fill name, city, state, and country.'),
        findsOneWidget,
      );
      expect(server.callsTo('userProfile.upsertMyProfile'), isEmpty);
    });

    testWidgets('a save that fails says so and keeps the form', (
      tester,
    ) async {
      await edit(tester);
      await press(tester, find.text('Save Changes'));
      expect(
        find.text('Couldn’t save your profile. Try again.'),
        findsOneWidget,
      );
      expect(find.text('Save Changes'), findsOneWidget);
    });

    testWidgets('Cancel leaves it as it was', (tester) async {
      await edit(tester);
      await press(tester, find.byTooltip('Cancel'));
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(server.callsTo('userProfile.upsertMyProfile'), isEmpty);
    });

    testWidgets('the city and state can be typed instead', (tester) async {
      await edit(tester);
      CrossFadeState shown() => tester
          .widget<AnimatedCrossFade>(find.byType(AnimatedCrossFade))
          .crossFadeState;
      expect(shown(), CrossFadeState.showFirst);
      await press(tester, find.byTooltip('Edit Details'));
      expect(shown(), CrossFadeState.showSecond);
      expect(find.widgetWithText(TextField, 'Boston'), findsOneWidget);
    });

    testWidgets('picking a suggested address fills in the rest', (
      tester,
    ) async {
      server.answers['googlePlaces.search'] = (args) => [
        GooglePlacePrediction(
          description: '1 Main St, Cambridge, MA, USA',
          placeId: 'place-1',
        ),
      ];
      server.answers['googlePlaces.getDetails'] = (args) => GooglePlaceDetails(
        formattedAddress: '1 Main St, Cambridge, MA 02142, USA',
        city: 'Cambridge',
        state: 'MA',
        country: 'USA',
      );
      await edit(tester);

      await tester.enterText(
        find.widgetWithText(TextField, '360 Huntington Ave'),
        '1 Main',
      );
      await tester.pumpAndSettle();
      expect(server.callsTo('googlePlaces.search').last, {'input': '1 Main'});
      await tester.tap(find.text('1 Main St, Cambridge, MA, USA'));
      await tester.pumpAndSettle();

      expect(server.callsTo('googlePlaces.getDetails'), [
        {'placeId': 'place-1'},
      ]);
      expect(find.text('Cambridge, MA, USA'), findsOneWidget);
    });

    testWidgets('a short address asks for no suggestions', (tester) async {
      await edit(tester);
      // Focused first: the field asks again for what it already holds.
      await tester.tap(find.widgetWithText(TextField, '360 Huntington Ave'));
      await tester.pumpAndSettle();
      final asked = server.callsTo('googlePlaces.search').length;
      await tester.enterText(
        find.widgetWithText(TextField, '360 Huntington Ave'),
        '1 ',
      );
      await tester.pumpAndSettle();
      expect(server.callsTo('googlePlaces.search'), hasLength(asked));
    });
  });

  testWidgets('a student sees their role and the campus assistant', (
    tester,
  ) async {
    useFakeApi();
    await open(tester, profile: _ada());
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Campus assistant'), findsOneWidget);
    expect(find.text('People & desks'), findsNothing);
    // No made-up counts.
    expect(find.text('Lost Items'), findsNothing);
    expect(find.text('Found Items'), findsNothing);
  });

  testWidgets('desk staff see their desk, their assistant and People & desks', (
    tester,
  ) async {
    useFakeApi().admin = true;
    final router = await showPage(
      tester,
      const ProfilePage(),
      size: const Size(900, 1600),
    );
    server.answers['userProfile.getMyProfile'] = (_) => _ada();
    await press(tester, find.text('Retry'));
    expect(find.text('Desk staff · Snell Library desk'), findsOneWidget);
    expect(find.text('AI assistant for staff'), findsOneWidget);
    expect(find.text('Campus assistant'), findsNothing);

    await press(tester, find.text('People & desks'));
    expect(router.routerDelegate.currentConfiguration.uri.path, '/people');
  });

  testWidgets('a ready-made demo profile shows no empty place', (
    tester,
  ) async {
    useFakeApi();
    await open(
      tester,
      profile: UserProfile(
        authUserId: signedIn.authUserId,
        name: 'Alex',
        city: '',
        state: '',
        country: '',
      ),
    );
    expect(find.text('Alex'), findsOneWidget);
    expect(find.textContaining(', ,'), findsNothing);
  });
}
