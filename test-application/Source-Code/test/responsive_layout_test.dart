import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/app_router.dart';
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

  Future<void> pumpAtSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('phone layout fills the available width', (tester) async {
    await pumpAtSize(tester, const Size(390, 844));

    expect(tester.getSize(find.byType(AppShell)).width, 390);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide layout is centered and limited to readable width', (
    tester,
  ) async {
    await pumpAtSize(tester, const Size(1280, 900));

    expect(tester.getSize(find.byType(AppShell)).width, 760);
    expect(tester.takeException(), isNull);
  });
}
