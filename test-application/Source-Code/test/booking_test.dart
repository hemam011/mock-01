import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/screens/booking_screen.dart';
import 'package:calm_campus/theme/app_theme.dart';

void main() {
  Future<void> pumpBooking(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.light, home: const BookingScreen()),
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

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'booking offers counsellor type, dates, slots and generates a private ID',
    (tester) async {
      await pumpBooking(tester);

      expect(find.text('Book counselling'), findsOneWidget);
      expect(find.text('Counsellor type'), findsOneWidget);
      expect(find.text('General counsellor'), findsOneWidget);
      expect(find.text('Academic counsellor'), findsOneWidget);
      expect(find.text('Wellness coach'), findsOneWidget);
      expect(find.text('Peer listener'), findsOneWidget);
      expect(find.text('Available date'), findsOneWidget);
      expect(find.text('Time slot'), findsOneWidget);
      expect(find.text('9:00 AM'), findsOneWidget);
      expect(find.text('4:30 PM'), findsOneWidget);
      expect(find.byKey(const Key('booking-date-0')), findsOneWidget);
      expect(find.text('Private chat'), findsOneWidget);
      expect(find.text('Voice call'), findsOneWidget);
      expect(find.text('In person'), findsOneWidget);

      // No personal identification fields anywhere on the booking form.
      expect(find.byType(TextFormField), findsNothing);
      expect(find.textContaining('Student ID'), findsNothing);
      expect(find.textContaining('Email'), findsNothing);

      await scrollToAndTap(tester, find.text('Wellness coach'));
      await scrollToAndTap(tester, find.byKey(const Key('booking-date-2')));
      await scrollToAndTap(tester, find.byKey(const Key('booking-slot-4')));
      await scrollToAndTap(tester, find.text('Voice call'));
      await scrollToAndTap(tester, find.byKey(const Key('booking-consent')));
      await scrollToAndTap(tester, find.byKey(const Key('booking-confirm')));

      expect(find.text('Booking requested anonymously'), findsOneWidget);
      expect(
        find.byKey(const Key('booking-local-confirmation')),
        findsOneWidget,
      );
      expect(find.text('Your private booking ID'), findsOneWidget);
      final idFinder = find.descendant(
        of: find.byKey(const Key('booking-id')),
        matching: find.textContaining('CC-'),
      );
      expect(idFinder, findsOneWidget);
      final idText = tester.widget<Text>(idFinder).data!;
      expect(RegExp(r'^CC-[A-Z2-9]{4}-[A-Z2-9]{4}$').hasMatch(idText), isTrue);
      expect(find.text('Wellness coach'), findsOneWidget);
      expect(find.text('Voice call'), findsOneWidget);
      expect(find.text('Not required (anonymous)'), findsOneWidget);

      // The private ID can be used to track the local request.
      await scrollToAndTap(tester, find.byKey(const Key('track-booking-id')));
      await tester.enterText(
        find.byKey(const Key('track-booking-id')),
        idText.toLowerCase(),
      );
      await scrollToAndTap(tester, find.byKey(const Key('track-request')));
      expect(find.text('Private ID: $idText'), findsOneWidget);

      // Booking was persisted privately on this device.
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('calm_campus_appointments_v1');
      expect(raw, isNotNull);
      final decoded = jsonDecode(raw!) as List;
      expect(decoded.first['bookingId'], idText);
      expect(decoded.first['counsellorType'], 'Wellness coach');
      expect(decoded.first['timeSlot'], '3:30 PM');
      expect(decoded.first['anonymous'], true);
      expect(prefs.getString('calm_campus_booking_consent_v1'), isNotNull);
    },
  );

  testWidgets('tracking an unknown ID reports no local request', (
    tester,
  ) async {
    await pumpBooking(tester);

    await scrollToAndTap(tester, find.byKey(const Key('track-booking-id')));
    await tester.enterText(
      find.byKey(const Key('track-booking-id')),
      'CC-0000-0000',
    );
    await scrollToAndTap(tester, find.byKey(const Key('track-request')));
    expect(
      find.text('No request with this ID is saved on this device.'),
      findsOneWidget,
    );
  });
}
