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

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('mood check-in offers 5 moods, optional journal, saves privately',
      (tester) async {
    await pumpApp(tester);

    // Open the mood check-in page from dashboard (section action, not resource tile).
    await tester.tap(find.widgetWithText(TextButton, 'Open'));
    await tester.pumpAndSettle();

    expect(find.text('Mood check-in'), findsOneWidget);
    expect(find.text('Very happy'), findsOneWidget);
    expect(find.text('Happy'), findsOneWidget);
    expect(find.text('Neutral'), findsOneWidget);
    expect(find.text('Sad'), findsOneWidget);
    expect(find.text('Stressed'), findsOneWidget);
    expect(find.text('Journal (optional)'), findsOneWidget);
    expect(find.textContaining('Private to this device'), findsOneWidget);

    // Save without selecting mood should be disabled.
    final saveButton = tester.widget<FilledButton>(
      find.byKey(const Key('save-checkin')),
    );
    expect(saveButton.onPressed, isNull);

    // Select mood, leave journal empty (optional), save.
    await tester.tap(find.byKey(const Key('mood-stressed')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-checkin')));
    await tester.tap(find.byKey(const Key('save-checkin')));
    await tester.pumpAndSettle();

    // Back on dashboard with saved mood shown.
    expect(find.textContaining('Checked in as Stressed'), findsOneWidget);

    // Verify stored privately in SharedPreferences (local-only).
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('calm_campus_mood_checkins_v1');
    expect(raw, isNotNull);
    expect(raw, contains('Stressed'));
    expect(raw, contains('"journal":""'));

    // Re-open and confirm it shows in recent check-ins; add one with journal.
    await tester.tap(find.widgetWithText(TextButton, 'Open'));
    await tester.pumpAndSettle();
    expect(find.text('Recent check-ins'), findsOneWidget);
    expect(find.text('Stressed'), findsWidgets);

    await tester.tap(find.byKey(const Key('mood-very-happy')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('mood-journal')), 'Had a great study session');
    await tester.ensureVisible(find.byKey(const Key('save-checkin')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-checkin')), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.textContaining('Checked in as Very happy'), findsOneWidget);
    expect(find.textContaining('Journal saved privately'), findsOneWidget);

    final prefs2 = await SharedPreferences.getInstance();
    final raw2 = prefs2.getString('calm_campus_mood_checkins_v1');
    expect(raw2, contains('Very happy'));
    expect(raw2, contains('Had a great study session'));
  });
}
