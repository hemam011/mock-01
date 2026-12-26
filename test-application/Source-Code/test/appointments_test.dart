import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/main.dart';
import 'package:calm_campus/screens/appointments_screen.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';
import 'package:calm_campus/theme/app_theme.dart';

const _appointmentsJson =
    '['
    '{'
    '"id":"a1","type":"counselling","title":"Anonymous counselling",'
    '"subtitle":"General counsellor","whenLabel":"Today, 4:30 PM",'
    '"channel":"Private chat","anonymous":true,"bookingId":"CC-TEST-0001",'
    '"counsellorType":"General counsellor","timeSlot":"4:30 PM",'
    '"status":"confirmed","cancelRequested":false,"rescheduleRequested":false'
    '},'
    '{'
    '"id":"a2","type":"counselling","title":"Anonymous counselling",'
    '"subtitle":"Academic counsellor","whenLabel":"Tomorrow, 11:30 AM",'
    '"channel":"Voice call","anonymous":true,"bookingId":"CC-TEST-0002",'
    '"counsellorType":"Academic counsellor","timeSlot":"11:30 AM",'
    '"status":"pending","cancelRequested":false,"rescheduleRequested":false'
    '},'
    '{'
    '"id":"a3","type":"wellness","title":"Wellness check-in",'
    '"subtitle":"Breathing and grounding","whenLabel":"Yesterday, 9:00 AM",'
    '"channel":"Quiet room B","anonymous":true,'
    '"status":"completed","cancelRequested":false,"rescheduleRequested":false'
    '}'
    ']';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'calm_campus_appointments_v1': _appointmentsJson,
    });
    splashCompleted.value = true;
    onboardingCompleted.value = true;
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
  });

  Future<void> pumpAppointments(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const AppointmentsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollToAndTap(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('shows pending, confirmed and completed sessions privately', (
    tester,
  ) async {
    await pumpAppointments(tester);

    expect(find.text('Your appointments'), findsOneWidget);
    expect(find.text('Track with private booking ID'), findsOneWidget);
    expect(find.text('Session status'), findsOneWidget);
    expect(find.byKey(const Key('appointments-tab-pending')), findsOneWidget);
    expect(find.byKey(const Key('appointments-tab-confirmed')), findsOneWidget);
    expect(find.byKey(const Key('appointments-tab-completed')), findsOneWidget);

    // Default: Pending tab.
    expect(find.text('Academic counsellor • ID: CC-TEST-0002'), findsOneWidget);
    expect(find.text('Pending (1)'), findsOneWidget);
    expect(find.text('Confirmed (1)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);
    expect(find.textContaining('Student ID'), findsNothing);
    expect(find.textContaining('@'), findsNothing);

    await scrollToAndTap(
      tester,
      find.byKey(const Key('appointments-tab-confirmed')),
    );
    expect(find.text('General counsellor • ID: CC-TEST-0001'), findsOneWidget);
    expect(find.text('Cancel session'), findsOneWidget);
    expect(find.text('Reschedule'), findsOneWidget);

    await scrollToAndTap(
      tester,
      find.byKey(const Key('appointments-tab-completed')),
    );
    expect(find.text('Breathing and grounding'), findsOneWidget);
    expect(
      find.text('This session is complete. Your privacy remains intact.'),
      findsOneWidget,
    );
    expect(find.text('Cancel session'), findsNothing);
  });

  testWidgets('tracks a booking by private ID and handles unknown IDs', (
    tester,
  ) async {
    await pumpAppointments(tester);

    await scrollToAndTap(tester, find.byKey(const Key('appointment-track-id')));
    await tester.enterText(
      find.byKey(const Key('appointment-track-id')),
      'cc-test-0001',
    );
    await scrollToAndTap(
      tester,
      find.byKey(const Key('appointment-track-submit')),
    );

    expect(find.byKey(const Key('appointment-tracked-result')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('appointment-tracked-status')),
        matching: find.text('Confirmed'),
      ),
      findsOneWidget,
    );
    expect(find.text('Found: CC-TEST-0001'), findsOneWidget);
    expect(find.text('Confirmed (1)'), findsWidgets);

    await scrollToAndTap(tester, find.byKey(const Key('appointment-track-id')));
    await tester.enterText(
      find.byKey(const Key('appointment-track-id')),
      'CC-0000-0000',
    );
    await scrollToAndTap(
      tester,
      find.byKey(const Key('appointment-track-submit')),
    );
    expect(
      find.text('No request with this ID is saved on this device.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'cancellation and reschedule requests are saved and withdrawable',
    (tester) async {
      await pumpAppointments(tester);

      await scrollToAndTap(
        tester,
        find.byKey(const Key('appointments-tab-confirmed')),
      );

      // Request cancellation.
      await scrollToAndTap(tester, find.byKey(const Key('request-cancel-a1')));
      expect(find.byKey(const Key('cancel-requested-a1')), findsOneWidget);
      expect(find.textContaining('Cancellation requested'), findsWidgets);
      var prefs = await SharedPreferences.getInstance();
      var stored =
          jsonDecode(prefs.getString('calm_campus_appointments_v1')!) as List;
      expect(
        stored.firstWhere((e) => e['id'] == 'a1')['cancelRequested'],
        true,
      );

      // Let the confirmation snackbar clear before tapping the card again.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Withdraw cancellation.
      await scrollToAndTap(
        tester,
        find.byKey(const Key('withdraw-request-a1')),
      );
      expect(find.byKey(const Key('cancel-requested-a1')), findsNothing);

      // Request a reschedule.
      await scrollToAndTap(
        tester,
        find.byKey(const Key('request-reschedule-a1')),
      );
      await scrollToAndTap(tester, find.byKey(const Key('reschedule-date-2')));
      await scrollToAndTap(tester, find.byKey(const Key('reschedule-slot-4')));
      await scrollToAndTap(tester, find.byKey(const Key('reschedule-confirm')));

      expect(find.byKey(const Key('reschedule-requested-a1')), findsOneWidget);
      expect(find.textContaining('Reschedule requested for'), findsWidgets);
      prefs = await SharedPreferences.getInstance();
      stored =
          jsonDecode(prefs.getString('calm_campus_appointments_v1')!) as List;
      final saved = stored.firstWhere((e) => e['id'] == 'a1');
      expect(saved['rescheduleRequested'], true);
      expect(saved['requestedWhenLabel'], contains('3:30 PM'));
      expect(saved['cancelRequested'], false);
    },
  );

  testWidgets('upcoming appointment shows an explicitly local reminder', (
    tester,
  ) async {
    final today = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'calm_campus_appointments_v1',
      jsonEncode([
        {
          'id': 'reminder-1',
          'type': 'counselling',
          'title': 'Anonymous counselling',
          'subtitle': 'General counsellor',
          'whenLabel': 'Today, 4:30 PM',
          'channel': 'Private chat',
          'anonymous': true,
          'bookingId': 'CC-REMIND-0001',
          'counsellorType': 'General counsellor',
          'timeSlot': '4:30 PM',
          'scheduledAt': DateTime(
            today.year,
            today.month,
            today.day,
          ).toIso8601String(),
          'status': 'confirmed',
        },
      ]),
    );

    await pumpAppointments(tester);

    expect(find.byKey(const Key('appointment-local-reminder')), findsOneWidget);
    expect(find.textContaining('Local demo reminder:'), findsOneWidget);
    expect(
      find.textContaining('no background or server notifications'),
      findsOneWidget,
    );
  });

  testWidgets('dashboard View all opens the appointments page', (tester) async {
    await pumpAppointments(tester);
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pumpAndSettle();

    await scrollToAndTap(
      tester,
      find.byKey(const Key('appointments-view-all')),
    );
    expect(find.text('Your appointments'), findsOneWidget);
    expect(find.text('Track with private booking ID'), findsOneWidget);
  });
}
