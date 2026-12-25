import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/main.dart';
import 'package:calm_campus/screens/onboarding_screen.dart';
import 'package:calm_campus/screens/splash_screen.dart';
import 'package:calm_campus/screens/welcome_screen.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';
import 'package:calm_campus/widgets/onboarding_illustration.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    splashCompleted.value = false;
    onboardingCompleted.value = false;
    sessionProfile.value = null;
  });

  testWidgets('Splash leads into three onboarding pages and Get Started opens Home',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Anonymous counselling'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Get Started'), findsNothing);
    expect(find.byType(OnboardingIllustration), findsOneWidget);
    expect(find.byType(AnimatedContainer), findsNWidgets(3));

    await tester.tap(find.byKey(const Key('onboarding-action')));
    await tester.pumpAndSettle();
    expect(find.text('Mood tracking'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-action')));
    await tester.pumpAndSettle();
    expect(find.text('Wellness resources'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-action')));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Continue anonymously'), findsOneWidget);
    expect(onboardingCompleted.value, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('calm_campus_onboarding_completed'), isTrue);

    await tester.tap(find.byKey(const Key('welcome-anonymous')));
    await tester.pumpAndSettle();
    expect(find.text('Mood check-in'), findsOneWidget);
    expect(sessionProfile.value?.role, SessionRole.anonymous);
  });

  testWidgets('Skip finishes onboarding and opens Welcome', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(onboardingCompleted.value, isTrue);
  });
}
