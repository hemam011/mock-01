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
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('mood history shows weekly/monthly charts and saved check-ins without identification',
      (tester) async {
    // Seed a couple of saved check-ins (local-only). No name/email/id.
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'calm_campus_mood_checkins_v1': '['
          '{"id":"1","mood":"Happy","createdAt":"${now.subtract(const Duration(days: 1)).toIso8601String()}","journal":"Felt okay after class"},'
          '{"id":"2","mood":"Stressed","createdAt":"${now.subtract(const Duration(days: 2)).toIso8601String()}","journal":""},'
          '{"id":"3","mood":"Very happy","createdAt":"${now.subtract(const Duration(days: 10)).toIso8601String()}","journal":"Great day"}'
          ']',
    });

    await pumpApp(tester);

    // Open history from dashboard.
    await tester.tap(find.widgetWithText(TextButton, 'History'));
    await tester.pumpAndSettle();

    expect(find.text('Mood history'), findsOneWidget);
    expect(find.textContaining('private', findRichText: false), findsWidgets);
    expect(find.text('Weekly mood chart'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);

    // Saved check-ins (no personal identification shown).
    expect(find.text('Saved check-ins'), findsOneWidget);
    expect(find.text('Happy'), findsWidgets);
    expect(find.text('Stressed'), findsWidgets);
    expect(find.text('Felt okay after class'), findsOneWidget);
    expect(find.text('No journal note added.'), findsOneWidget);
    // No identity fields.
    expect(find.textContaining('@'), findsNothing);
    expect(find.textContaining('Student'), findsNothing);

    // Switch to monthly view.
    await tester.tap(find.byKey(const Key('period-monthly')));
    await tester.pumpAndSettle();
    expect(find.text('Monthly mood chart'), findsOneWidget);
    // Monthly period includes the older entry too.
    expect(find.text('Very happy'), findsWidgets);
    expect(find.text('Great day'), findsOneWidget);

    // Switch back to weekly.
    await tester.tap(find.byKey(const Key('period-weekly')));
    await tester.pumpAndSettle();
    expect(find.text('Weekly mood chart'), findsOneWidget);
  });
}
