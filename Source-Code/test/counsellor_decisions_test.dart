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
    '"id":"r1","type":"counselling","title":"Anonymous counselling",'
    '"subtitle":"Academic counsellor","whenLabel":"Tomorrow, 11:30 AM",'
    '"channel":"Private chat","anonymous":true,"bookingId":"CC-TEST-0002",'
    '"counsellorType":"Academic counsellor","timeSlot":"11:30 AM",'
    '"status":"pending","cancelRequested":false,"rescheduleRequested":false'
    '},'
    '{'
    '"id":"r2","type":"counselling","title":"Anonymous counselling",'
    '"subtitle":"General counsellor","whenLabel":"Today, 4:30 PM",'
    '"channel":"Voice call","anonymous":true,"bookingId":"CC-TEST-0001",'
    '"counsellorType":"General counsellor","timeSlot":"4:30 PM",'
    '"status":"pending","cancelRequested":true,"rescheduleRequested":false'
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
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('counsellor can accept a request and update booking status', (
    tester,
  ) async {
    await pumpAt(tester, '/counsellor');
    expect(find.byKey(const Key('counsellor-request-r1')), findsOneWidget);

    await scrollToAndTap(tester, find.byKey(const Key('counsellor-accept-r1')));
    expect(
      find.text('Request accepted. Booking status is now Confirmed.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('counsellor-request-r1')), findsNothing);
    expect(find.byKey(const Key('counsellor-upcoming-r1')), findsOneWidget);

    final stored = await savedAppointments();
    final saved = stored.firstWhere((e) => e['id'] == 'r1');
    expect(saved['status'], 'confirmed');
    expect(saved['decision'], 'accepted');
    expect(saved['bookingId'], 'CC-TEST-0002');
    expect(jsonEncode(stored), isNot(contains('Hidden Student Name')));
  });

  testWidgets('counsellor can reject a request without sharing identity', (
    tester,
  ) async {
    await pumpAt(tester, '/counsellor');

    await scrollToAndTap(tester, find.byKey(const Key('counsellor-reject-r2')));
    expect(
      find.text('Request declined. Student confidentiality is preserved.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('counsellor-request-r2')), findsNothing);

    final stored = await savedAppointments();
    final saved = stored.firstWhere((e) => e['id'] == 'r2');
    expect(saved['status'], 'rejected');
    expect(saved['decision'], 'rejected');
    expect(saved['cancelRequested'], false);
    expect(jsonEncode(stored), isNot(contains('Hidden Student Name')));
  });

  testWidgets(
    'suggested alternative time reaches the student and can be accepted',
    (tester) async {
      await pumpAt(tester, '/counsellor');

      await scrollToAndTap(
        tester,
        find.byKey(const Key('counsellor-suggest-r1')),
      );
      expect(find.text('Suggest another time'), findsOneWidget);
      await scrollToAndTap(tester, find.byKey(const Key('alt-date-2')));
      await scrollToAndTap(tester, find.byKey(const Key('alt-slot-4')));
      await scrollToAndTap(tester, find.byKey(const Key('alt-confirm')));

      final stored = await savedAppointments();
      final saved = stored.firstWhere((e) => e['id'] == 'r1');
      expect(saved['status'], 'pending');
      expect(saved['decision'], 'alternativeSuggested');
      expect(saved['suggestedWhenLabel'], contains('3:30 PM'));

      // The counsellor view stays within the whitelist.
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final viewJson = jsonEncode(
        counsellorBookingsFrom(container.read(appointmentsProvider))
            .map((b) => b.toJson())
            .toList(),
      );
      expect(viewJson, contains('suggestedWhenLabel'));
      expect(viewJson, isNot(contains('Hidden Student Name')));

      // Student views the same request anonymously via their private booking ID.
      sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
      final router = await pumpAt(tester, '/appointments');
      await scrollToAndTap(
        tester,
        find.byKey(const Key('appointment-track-id')),
      );
      await tester.enterText(
        find.byKey(const Key('appointment-track-id')),
        'CC-TEST-0002',
      );
      await scrollToAndTap(
        tester,
        find.byKey(const Key('appointment-track-submit')),
      );
      expect(
        find.byKey(const Key('appointment-tracked-result')),
        findsOneWidget,
      );
      expect(find.textContaining('Counsellor suggested:'), findsWidgets);

      await scrollToAndTap(
        tester,
        find.byKey(const Key('accept-suggested-r1')),
      );
      final after = await savedAppointments();
      final confirmed = after.firstWhere((e) => e['id'] == 'r1');
      expect(confirmed['status'], 'confirmed');
      expect(confirmed['whenLabel'], contains('3:30 PM'));
      expect(confirmed['bookingId'], 'CC-TEST-0002');
      expect(confirmed['decision'], 'accepted');
      expect(confirmed['suggestedWhenLabel'], isNull);
      expect(router, isNotNull);
    },
  );

  testWidgets('non-counsellors cannot change booking statuses', (tester) async {
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
    await pumpAt(tester, '/');
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(appointmentsProvider.notifier);

    expect(() => notifier.acceptRequest('r1'), throwsStateError);
    expect(() => notifier.rejectRequest('r1'), throwsStateError);
    expect(
      () => notifier.suggestAlternative('r1', whenLabel: 'Tomorrow'),
      throwsStateError,
    );

    final stored = await savedAppointments();
    expect(stored.firstWhere((e) => e['id'] == 'r1')['status'], 'pending');
  });
}
