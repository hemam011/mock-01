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

    await tester.ensureVisible(find.byKey(const Key('book-counselling')));
    await tester.tap(find.byKey(const Key('book-counselling')));
    await tester.pumpAndSettle();
    expect(find.text('Book a session'), findsOneWidget);
    expect(find.text('Anonymous by default — no personal identification required.'),
        findsOneWidget);

    await tester.tap(find.byKey(const Key('booking-slot-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking-confirm')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Anonymous counselling booked for Tomorrow, 10:00 AM'),
        findsOneWidget);
    expect(find.text('Tomorrow, 10:00 AM'), findsWidgets);
    expect(find.text('Private chat'), findsWidgets);
  });
}
