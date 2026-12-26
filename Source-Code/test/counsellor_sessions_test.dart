import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/app_router.dart';
import 'package:calm_campus/data/counsellor_view.dart';
import 'package:calm_campus/state/calm_state.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';
import 'package:calm_campus/theme/app_theme.dart';

const _appointmentsJson =
    '['
    '{'
    '"id":"s1","type":"counselling","title":"Anonymous counselling",'
    '"subtitle":"Academic counsellor","whenLabel":"Tomorrow, 11:30 AM",'
    '"channel":"Private chat","anonymous":true,"bookingId":"CC-TEST-0001",'
    '"counsellorType":"Academic counsellor","timeSlot":"11:30 AM",'
    '"status":"confirmed","cancelRequested":false,"rescheduleRequested":false'
    '},'
    '{'
    '"id":"s2","type":"counselling","title":"Anonymous counselling",'
    '"subtitle":"General counsellor","whenLabel":"Yesterday, 2:00 PM",'
    '"channel":"Voice call","anonymous":true,"bookingId":"CC-TEST-0002",'
    '"counsellorType":"General counsellor","timeSlot":"2:00 PM",'
    '"status":"completed","cancelRequested":false,"rescheduleRequested":false'
    '}'
    ']';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'calm_campus_appointments_v1': _appointmentsJson,
      'calm_campus_session_name': 'Hidden Student Name',
    });
    splashCompleted.value = true;
    onboardingCompleted.value = true;
    sessionProfile.value = const SessionProfile(role: SessionRole.counsellor);
  });

  Future<GoRouter> pumpAt(WidgetTester tester, String route) async {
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
    router.go(route);
    await tester.pumpAndSettle();
    return router;
  }

  Future<List<dynamic>> savedAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    return jsonDecode(prefs.getString('calm_campus_appointments_v1')!) as List;
  }

  Future<void> scrollToAndTap(WidgetTester tester, Finder finder) async {
    final target = finder.first;
    await tester.scrollUntilVisible(
      target,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(target, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  testWidgets('counsellor can mark a scheduled session completed', (
    tester,
  ) async {
    await pumpAt(tester, '/counsellor/sessions');

    expect(find.byKey(const Key('counsellor-session-s1')), findsOneWidget);
    expect(find.byKey(const Key('counsellor-session-s2')), findsNothing);

    await scrollToAndTap(
      tester,
      find.byKey(const Key('counsellor-mark-completed-s1')),
    );
    expect(find.textContaining('marked completed'), findsOneWidget);
    expect(find.byKey(const Key('counsellor-session-s1')), findsNothing);

    final stored = await savedAppointments();
    final saved = stored.firstWhere((e) => e['id'] == 's1');
    expect(saved['status'], 'completed');
    expect(jsonEncode(stored), isNot(contains('Hidden Student Name')));
  });

  testWidgets('completed tab shows completed sessions and can restore', (
    tester,
  ) async {
    await pumpAt(tester, '/counsellor/sessions');
    await scrollToAndTap(
      tester,
      find.byKey(const Key('counsellor-sessions-tab-completed')),
    );
    expect(find.byKey(const Key('counsellor-session-s2')), findsOneWidget);

    await scrollToAndTap(tester, find.byKey(const Key('counsellor-reopen-s2')));
    final stored = await savedAppointments();
    final saved = stored.firstWhere((e) => e['id'] == 's2');
    expect(saved['status'], 'confirmed');
  });

  testWidgets('availability toggle is saved and hides booking slots', (
    tester,
  ) async {
    // Disable Monday 9:00 AM slot (weekday 1).
    await pumpAt(tester, '/counsellor/sessions');
    await scrollToAndTap(tester, find.byKey(const Key('availability-day-1')));
    await scrollToAndTap(tester, find.byKey(const Key('availability-slot-0')));

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('calm_campus_counsellor_availability_v1');
    expect(raw, isNotNull);
    expect(raw, isNot(contains('1-9:00 AM')));

    // Student booking should show that slot as unavailable on a Monday.
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
    await pumpAt(tester, '/booking');

    // Pick a Monday date (find which of the next 7 days is Monday).
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final mondayIndex = List.generate(
      7,
      (i) => today.add(Duration(days: i)),
    ).indexWhere((d) => d.weekday == DateTime.monday);
    if (mondayIndex >= 0) {
      await scrollToAndTap(
        tester,
        find.byKey(Key('booking-date-$mondayIndex')),
      );
      // 9:00 AM slot should be disabled.
      final chip = tester.widget<ChoiceChip>(
        find.byKey(const Key('booking-slot-0')),
      );
      expect(chip.onSelected, isNull);
    }
  });

  testWidgets('non-counsellor cannot mutate availability or session status', (
    tester,
  ) async {
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
    await pumpAt(tester, '/');
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final appts = container.read(appointmentsProvider.notifier);
    final avail = container.read(counsellorAvailabilityProvider.notifier);

    expect(
      () => appts.updateStatusAsCounsellor('s1', AppointmentStatus.completed),
      throwsStateError,
    );
    expect(() => avail.setAcceptingRequests(false), throwsStateError);
    expect(() => avail.toggleSlot(1, '9:00 AM'), throwsStateError);

    // Projection remains identity-free.
    final view = counsellorBookingsFrom(container.read(appointmentsProvider));
    final json = jsonEncode(view.map((e) => e.toJson()).toList());
    expect(json, isNot(contains('Hidden Student Name')));
  });
}
