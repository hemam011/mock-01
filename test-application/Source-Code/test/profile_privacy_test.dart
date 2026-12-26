import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/screens/profile_screen.dart';
import 'package:calm_campus/state/session_state.dart';
import 'package:calm_campus/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
  });

  testWidgets('privacy details and confirmed data deletion are available', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: ProfileScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Privacy & your data'), findsOneWidget);
    expect(find.textContaining('no secure backend'), findsOneWidget);
    expect(find.textContaining('safety or legal limits'), findsOneWidget);

    final deleteAction = find.byKey(const Key('privacy-delete-local-data'));
    await tester.ensureVisible(deleteAction);
    await tester.tap(deleteAction);
    await tester.pumpAndSettle();

    expect(find.text('Delete local data?'), findsOneWidget);
    expect(
      find.textContaining('Counsellor service information will remain.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Keep data'));
    await tester.pumpAndSettle();
    expect(find.text('Delete local data?'), findsNothing);
  });
}
