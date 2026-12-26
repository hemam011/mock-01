import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/main.dart';
import 'package:calm_campus/screens/login_screen.dart';
import 'package:calm_campus/screens/welcome_screen.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    counsellorDemoCodeOverride = 'CAMP1234';
    splashCompleted.value = true;
    onboardingCompleted.value = true;
    sessionProfile.value = null;
  });

  Future<void> pumpWelcome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  }

  testWidgets(
    'Continue anonymously is the main option and unlocks basic features',
    (tester) async {
      await pumpWelcome(tester);

      expect(find.text('Continue anonymously'), findsOneWidget);
      expect(find.text('No personal details required'), findsOneWidget);
      expect(find.text('Student login'), findsOneWidget);
      expect(find.text('Counsellor login'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);

      await tester.tap(find.byKey(const Key('welcome-anonymous')));
      await tester.pumpAndSettle();

      expect(find.text('Mood check-in'), findsOneWidget);
      expect(sessionProfile.value?.role, SessionRole.anonymous);
      expect(sessionProfile.value?.displayName, isNull);
      expect(sessionProfile.value?.email, isNull);

      // Every basic tab is reachable with zero identification.
      await tester.tap(find.byType(NavigationDestination).at(1));
      await tester.pumpAndSettle();
      expect(find.text('Breathe in gently'), findsOneWidget);

      await tester.tap(find.byType(NavigationDestination).at(2));
      await tester.pumpAndSettle();
      expect(find.text('Weekly calm minutes'), findsOneWidget);

      await tester.tap(find.byType(NavigationDestination).at(3));
      await tester.pumpAndSettle();
      expect(find.text('Anonymous explorer'), findsOneWidget);
      expect(find.text('Student login (optional)'), findsOneWidget);
      expect(find.text('Counsellor login'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('calm_campus_session_role'), 'anonymous');
    },
  );

  testWidgets('Optional student login accepts an optional display name', (
    tester,
  ) async {
    await pumpWelcome(tester);
    await tester.tap(find.byKey(const Key('welcome-student')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Student login'), findsWidgets);
    expect(find.byKey(const Key('counsellor-code')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('student-email')),
      'sam@campus.edu',
    );
    // Display name intentionally left blank.
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Mood check-in'), findsOneWidget);
    expect(sessionProfile.value?.role, SessionRole.student);
    expect(sessionProfile.value?.email, 'sam@campus.edu');
    expect(sessionProfile.value?.title, 'Student');

    await tester.tap(find.byType(NavigationDestination).at(3));
    await tester.pumpAndSettle();
    expect(find.text('Student session'), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(sessionProfile.value, isNull);
  });

  testWidgets('Counsellor login is separate and requires an access code', (
    tester,
  ) async {
    await pumpWelcome(tester);
    await tester.tap(find.byKey(const Key('welcome-counsellor')));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Counsellor login'), findsWidgets);
    expect(find.byKey(const Key('student-name')), findsNothing);
    expect(find.byKey(const Key('counsellor-code')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('counsellor-email')),
      'dr.lee@campus.edu',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your counsellor access code'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('counsellor-code')),
      'WRONGCODE',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Invalid counsellor demo code.'), findsOneWidget);
    expect(sessionProfile.value, isNull);

    await tester.enterText(
      find.byKey(const Key('counsellor-code')),
      'CAMP1234',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Counsellor workspace'), findsOneWidget);
    expect(sessionProfile.value?.role, SessionRole.counsellor);
    expect(sessionProfile.value?.email, 'dr.lee@campus.edu');

    // Access code is never persisted.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('calm_campus_session_role'), isNull);
    expect(prefs.getString('calm_campus_session_email'), isNull);
    expect(
      prefs.getKeys().any(
        (k) => (prefs.getString(k) ?? '').contains('CAMP1234'),
      ),
      isFalse,
    );

    await tester.tap(find.byKey(const Key('counsellor-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(NavigationDestination).at(3));
    await tester.pumpAndSettle();
    expect(
      find.text('Local counsellor demo · dr.lee@campus.edu'),
      findsOneWidget,
    );
    expect(find.text('Counsellor session'), findsOneWidget);
  });

  test(
    'a previously saved counsellor role cannot restore after restart',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('calm_campus_session_role', 'counsellor');
      await prefs.setString('calm_campus_session_email', 'staff@campus.edu');

      await loadSession();

      expect(sessionProfile.value, isNull);
      expect(prefs.getString('calm_campus_session_role'), isNull);
      expect(prefs.getString('calm_campus_session_email'), isNull);
    },
  );

  testWidgets('Student login screen offers an anonymous fallback', (
    tester,
  ) async {
    await pumpWelcome(tester);
    await tester.tap(find.byKey(const Key('welcome-student')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('login-anonymous-fallback')));
    await tester.pumpAndSettle();

    expect(find.text('Mood check-in'), findsOneWidget);
    expect(sessionProfile.value?.role, SessionRole.anonymous);
  });
}
