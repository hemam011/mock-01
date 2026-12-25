import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calm_campus/main.dart';
import 'package:calm_campus/screens/splash_screen.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';
import 'package:calm_campus/theme/app_colors.dart';
import 'package:calm_campus/widgets/calm_campus_logo.dart';

void main() {
  setUp(() {
    splashCompleted.value = false;
    onboardingCompleted.value = true;
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
  });

  testWidgets('Splash screen shows the logo, tagline and smooth loading progress',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(CalmCampusLogo), findsOneWidget);
    expect(find.text('Your Space. Your Wellbeing.'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText && widget.text.toPlainText() == 'CalmCampus',
      ),
      findsOneWidget,
    );

    final splashContext = tester.element(find.byType(SplashScreen));
    expect(Theme.of(splashContext).colorScheme.surface, AppColors.white);

    // Progress builds smoothly over the splash duration.
    await tester.pump(const Duration(milliseconds: 1300));
    final midProgress = tester.widget<FractionallySizedBox>(
      find.byKey(const Key('splash-progress')),
    );
    expect(midProgress.widthFactor, greaterThan(0.1));
    expect(midProgress.widthFactor, lessThan(0.95));

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Mood check-in'), findsOneWidget);
    expect(splashCompleted.value, isTrue);
  });

  testWidgets('Back navigation from splash opens Home and never replays splash',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    await Navigator.of(
      tester.element(find.byType(SplashScreen)),
    ).maybePop();
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Mood check-in'), findsOneWidget);
    expect(splashCompleted.value, isTrue);

    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/splash');
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Mood check-in'), findsOneWidget);
  });
}
