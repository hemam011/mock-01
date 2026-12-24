import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/breathe_screen.dart';
import 'screens/home_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';

/// Tracks whether the launch splash has completed so browser back/forward
/// navigation never replays it.
final ValueNotifier<bool> splashCompleted = ValueNotifier<bool>(false);

/// Creates the app router. A fresh instance is used per [CalmCampusApp] so
/// navigation state never leaks between app runs or widget tests.
GoRouter createAppRouter() => GoRouter(
  initialLocation: '/splash',
  refreshListenable: splashCompleted,
  redirect: (context, state) {
    final isPreview = state.uri.queryParameters['preview'] == '1';
    if (state.matchedLocation == '/splash' &&
        splashCompleted.value &&
        !isPreview) {
      return '/';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => SplashScreen(
        autoAdvance: state.uri.queryParameters['preview'] != '1',
        onFinished: () => splashCompleted.value = true,
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/breathe',
              builder: (context, state) => const BreatheScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/insights',
              builder: (context, state) => const InsightsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.air_rounded),
            selectedIcon: Icon(Icons.self_improvement_rounded),
            label: 'Breathe',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Your space',
          ),
        ],
      ),
    );
  }
}
