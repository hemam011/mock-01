import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/data/counsellor_view.dart';
import 'package:calm_campus/app_router.dart';
import 'package:calm_campus/screens/login_screen.dart';
import 'package:calm_campus/state/calm_state.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';
import 'package:calm_campus/theme/app_theme.dart';

const _appointmentsJson =
    '['
    '{'
    '"id":"c1","type":"counselling","title":"Anonymous counselling",'
    '"subtitle":"Academic counsellor","whenLabel":"Tomorrow, 11:30 AM",'
    '"channel":"Private chat","anonymous":true,"bookingId":"CC-DEMO-0002",'
    '"counsellorType":"Academic counsellor","timeSlot":"11:30 AM",'
    '"status":"pending","cancelRequested":false,"rescheduleRequested":false'
    '},'
    '{'
    '"id":"c2","type":"counselling","title":"Anonymous counselling",'
    '"subtitle":"General counsellor","whenLabel":"Today, 4:30 PM",'
    '"channel":"Private chat","anonymous":true,"bookingId":"CC-DEMO-0001",'
    '"counsellorType":"General counsellor","timeSlot":"4:30 PM",'
    '"status":"confirmed","cancelRequested":false,"rescheduleRequested":false'
    '},'
    '{'
    '"id":"c3","type":"wellness","title":"Wellness check-in",'
    '"subtitle":"Breathing and grounding","whenLabel":"Yesterday, 9:00 AM",'
    '"channel":"Quiet room B","anonymous":true,"status":"completed"'
    '}'
    ']';

void main() {
  setUp(() {
    counsellorDemoCodeOverride = 'CAMP1234';
    SharedPreferences.setMockInitialValues({
      'calm_campus_appointments_v1': _appointmentsJson,
      'calm_campus_mood_checkins_v1':
          '[{"id":"m1","mood":"Sad","createdAt":"2026-12-25T10:00:00",'
          '"journal":"Private journal text that must never be visible"}]',
      'calm_campus_session_name': 'Private Student Name',
    });
    splashCompleted.value = true;
    onboardingCompleted.value = true;
    sessionProfile.value = const SessionProfile(role: SessionRole.counsellor);
  });

  Future<void> pumpCounsellorRoute(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = createAppRouter();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    router.go('/counsellor');
    await tester.pumpAndSettle();
  }

  testWidgets('counsellor view is a strict whitelist of operational fields', (
    tester,
  ) async {
    await pumpCounsellorRoute(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final bookings = counsellorBookingsFrom(
      container.read(appointmentsProvider),
    );

    expect(bookings.length, 2); // wellness check-in excluded
    final json = bookings.map((b) => b.toJson()).toString();
    for (final forbidden in [
      'Private Student Name',
      'Private journal text',
      'Breathing and grounding',
      'mood',
      'email',
      'journal',
    ]) {
      expect(json, isNot(contains(forbidden)));
    }
    expect(json, contains('CC-DEMO-0002'));
    expect(json, contains('Academic counsellor'));
    expect(json, contains('Tomorrow, 11:30 AM'));
  });

  testWidgets(
    'authorised counsellor sees requests and upcoming sessions only',
    (tester) async {
      await pumpCounsellorRoute(tester);

      expect(find.text('Counsellor workspace'), findsOneWidget);
      expect(
        find.byKey(const Key('counsellor-privacy-banner')),
        findsOneWidget,
      );
      expect(find.text('Anonymous requests'), findsOneWidget);
      expect(find.text('Upcoming appointments'), findsOneWidget);
      expect(
        find.byKey(const Key('counsellor-summary-pending')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('counsellor-summary-upcoming')),
        findsOneWidget,
      );

      // Request card shows only authorised operational details.
      final requestCard = find.byKey(const Key('counsellor-request-c1'));
      expect(
        find.descendant(of: requestCard, matching: find.text('CC-DEMO-0002')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: requestCard,
          matching: find.text('Academic counsellor'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: requestCard,
          matching: find.text('Tomorrow, 11:30 AM'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: requestCard, matching: find.text('Private chat')),
        findsOneWidget,
      );

      // Upcoming card.
      expect(find.byKey(const Key('counsellor-upcoming-c2')), findsOneWidget);

      // Confidential student data is never rendered.
      expect(find.textContaining('Private Student Name'), findsNothing);
      expect(find.textContaining('Private journal'), findsNothing);
      expect(find.text('Wellness check-in'), findsNothing);
      expect(find.textContaining('@'), findsNothing);
    },
  );

  testWidgets('anonymous and student visitors are blocked from the workspace', (
    tester,
  ) async {
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
    await pumpCounsellorRoute(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Counsellor login'), findsWidgets);
    expect(find.text('Counsellor workspace'), findsNothing);

    sessionProfile.value = SessionProfile(
      role: SessionRole.student,
      email: 'student@campus.edu',
    );
    await pumpCounsellorRoute(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Counsellor workspace'), findsNothing);
  });

  test('only the configured local demo code grants counsellor access', () {
    expect(verifyCounsellorAccessCode('CAMP1234'), isTrue);
    expect(verifyCounsellorAccessCode(' camp1234 '), isTrue);
    expect(verifyCounsellorAccessCode('CC-STAFF-2026'), isFalse);
    expect(verifyCounsellorAccessCode('GUESS123'), isFalse);
    expect(verifyCounsellorAccessCode(''), isFalse);
    counsellorDemoCodeOverride = '';
    expect(verifyCounsellorAccessCode('CAMP1234'), isFalse);
  });
}
