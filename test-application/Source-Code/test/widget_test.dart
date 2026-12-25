import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:calm_campus/main.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';
import 'package:calm_campus/theme/app_colors.dart';

void main() {
  setUp(() {
    splashCompleted.value = false;
    onboardingCompleted.value = true;
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
  });

  testWidgets('CalmCampus renders its themed home screen and navigation',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    // Let the splash screen finish and transition into the main shell.
    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, friend'), findsOneWidget);
    expect(find.text('Mood check-in'), findsOneWidget);
    expect(find.text('Your appointments'), findsOneWidget);
    expect(find.byIcon(Icons.spa_rounded), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);

    final theme = Theme.of(tester.element(find.byType(NavigationBar)));
    expect(theme.colorScheme.primary, AppColors.lavenderDeep);
    expect(theme.colorScheme.secondary, AppColors.mintDeep);
    expect(theme.colorScheme.surface, AppColors.white);

    await tester.tap(find.byType(NavigationDestination).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Breathe in gently'), findsOneWidget);

    await tester.tap(find.byType(NavigationDestination).at(2));
    await tester.pumpAndSettle();
    expect(find.text('Weekly calm minutes'), findsOneWidget);

    await tester.tap(find.byType(NavigationDestination).at(3));
    await tester.pumpAndSettle();
    expect(find.text('Anonymous explorer'), findsOneWidget);
  });
}
