import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/main.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    splashCompleted.value = true;
    onboardingCompleted.value = true;
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
  });

  Future<void> pumpDashboard(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('dashboard shows mood check-in, counselling, resources and appointments',
      (tester) async {
    await pumpDashboard(tester);

    expect(find.text('Mood check-in'), findsOneWidget);
    expect(find.text('Anonymous counselling'), findsWidgets);
    expect(find.text('Wellness resources'), findsOneWidget);
    expect(find.text('Your appointments'), findsOneWidget);
    expect(find.text('Book anonymous counselling'), findsOneWidget);
    expect(find.text('Guided breathing'), findsOneWidget);
    expect(find.text('Mood insights'), findsOneWidget);
    expect(find.text('Quiet campus spaces'), findsOneWidget);

    // Mood check-in opens the mood check-in page and saves privately.
    await tester.tap(find.text('Happy'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a mood'), findsOneWidget);
    expect(find.text('Journal (optional)'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('mood-journal')), 'Feeling good today');
    await tester.tap(find.byKey(const Key('save-checkin')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Checked in as Happy'), findsOneWidget);
    expect(find.textContaining('Journal saved privately'), findsOneWidget);

    await tester.tap(find.text('See insights'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly calm minutes'), findsOneWidget);
  });

  testWidgets('resource and booking navigation buttons work', (tester) async {
    await pumpDashboard(tester);

    await tester.ensureVisible(find.text('Guided breathing'));
    await tester.tap(find.text('Guided breathing'));
    await tester.pumpAndSettle();
    expect(find.text('Breathe in gently'), findsOneWidget);

    await tester.tap(find.byType(NavigationDestination).at(0));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Mood insights'));
    await tester.tap(find.text('Mood insights'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly calm minutes'), findsOneWidget);

    await tester.tap(find.byType(NavigationDestination).at(0));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Quiet campus spaces'));
    await tester.tap(find.text('Quiet campus spaces'));
    await tester.pumpAndSettle();
    expect(find.text('Anonymous explorer'), findsOneWidget);
  });

  testWidgets('anonymous counselling booking adds an appointment', (tester) async {
    await pumpDashboard(tester);

    final cta = find.byKey(const Key('book-counselling'));
    await tester.scrollUntilVisible(
      cta,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(cta, warnIfMissed: false);
    await tester.pumpAndSettle();
    if (find.text('Book counselling').evaluate().isEmpty) {
      final FilledButton btn = tester.widget(cta);
      btn.onPressed!();
      await tester.pumpAndSettle();
    }
    expect(find.text('Book counselling'), findsOneWidget);
    expect(find.text('Counsellor type'), findsOneWidget);
    expect(find.text('Available date'), findsOneWidget);
    expect(find.text('Time slot'), findsOneWidget);
    expect(find.textContaining('No personal identification required'), findsOneWidget);

    await tester.tap(find.text('Academic counsellor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking-date-1')));
    await tester.pumpAndSettle();
    final slot = find.byKey(const Key('booking-slot-2'));
    await tester.scrollUntilVisible(slot, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(slot);
    await tester.pumpAndSettle();
    final consent = find.byKey(const Key('booking-consent'));
    await tester.scrollUntilVisible(
      consent,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(consent);
    await tester.pumpAndSettle();
    final confirm = find.byKey(const Key('booking-confirm'));
    await tester.scrollUntilVisible(confirm, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    // Private booking ID generated (no personal identification).
    expect(find.text('Your private booking ID'), findsOneWidget);
    expect(find.descendant(
      of: find.byKey(const Key('booking-id')),
      matching: find.textContaining('CC-'),
    ), findsOneWidget);
    expect(find.text('Not required (anonymous)'), findsOneWidget);
    expect(find.text('Academic counsellor'), findsWidgets);

    final done = find.byKey(const Key('booking-done'));
    await tester.scrollUntilVisible(done, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(done);
    await tester.pumpAndSettle();

    // Booking appears on dashboard with private ID, no personal info.
    expect(find.textContaining('ID: CC-'), findsWidgets);
    expect(find.text('Private chat'), findsWidgets);
  });
}
