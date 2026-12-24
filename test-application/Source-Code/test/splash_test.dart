import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calm_campus/main.dart';
import 'package:calm_campus/screens/splash_screen.dart';
import 'package:calm_campus/theme/app_colors.dart';
import 'package:calm_campus/widgets/calm_campus_logo.dart';

void main() {
  testWidgets('Splash screen shows the CalmCampus logo and tagline before home',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(CalmCampusLogo), findsOneWidget);
    expect(find.text('Your Space. Your Wellbeing.'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is RichText && widget.text.toPlainText() == 'CalmCampus',
      ),
      findsOneWidget,
    );

    final splashContext = tester.element(find.byType(SplashScreen));
    expect(Theme.of(splashContext).colorScheme.surface, AppColors.white);

    await tester.pump(const Duration(milliseconds: 2800));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Quick calm'), findsOneWidget);
  });
}
