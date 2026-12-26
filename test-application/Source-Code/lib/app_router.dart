import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/appointments_screen.dart';
import 'screens/article_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/breathe_screen.dart';
import 'screens/counsellor_dashboard_screen.dart';
import 'screens/counsellor_sessions_screen.dart';
import 'screens/home_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/login_screen.dart';
import 'screens/mood_checkin_screen.dart';
import 'screens/mood_history_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/resources_screen.dart';
import 'screens/splash_screen.dart';
import 'data/wellness_resources.dart';
import 'screens/welcome_screen.dart';
import 'state/launch_state.dart';
import 'state/session_state.dart';
import 'widgets/counsellor_guard.dart';

/// First destination after the launch animation, based on the saved state.
/// Nothing about identity is required: an anonymous session unlocks the app.
String launchDestination() {
  if (!onboardingCompleted.value) return '/onboarding';
  if (sessionProfile.value == null) return '/welcome';
  return '/';
}

/// Creates the app router. A fresh instance is used per [CalmCampusApp] so
/// navigation state never leaks between app runs or widget tests.
GoRouter createAppRouter() => GoRouter(
  initialLocation: '/splash',
  refreshListenable: Listenable.merge([
    splashCompleted,
    onboardingCompleted,
    sessionProfile,
  ]),
  redirect: (context, state) {
    // Design previews may bypass the guard in debug builds only.
    if (kDebugMode && state.uri.queryParameters['preview'] == '1') return null;

    final location = state.matchedLocation;
    if (location == '/splash' && splashCompleted.value) {
      return launchDestination();
    }
    if (location == '/onboarding' && onboardingCompleted.value) {
      return launchDestination();
    }
    if ((location == '/welcome' || location == '/login/student') &&
        sessionProfile.value != null) {
      return '/';
    }
    if (location == '/login/counsellor' &&
        sessionProfile.value?.isCounsellor == true) {
      return '/counsellor';
    }
    if (location.startsWith('/counsellor') &&
        !(sessionProfile.value?.isCounsellor ?? false)) {
      return '/login/counsellor';
    }
    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => SplashScreen(
        autoAdvance: state.uri.queryParameters['preview'] != '1',
        onFinished: () {
          splashCompleted.value = true;
          GoRouter.of(context).go(launchDestination());
        },
      ),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => OnboardingScreen(
        initialPage:
            int.tryParse(state.uri.queryParameters['page'] ?? '0') ?? 0,
        onComplete: completeOnboarding,
      ),
    ),
    GoRoute(
      path: '/welcome',
      builder: (context, state) => const WelcomeScreen(),
    ),
    GoRoute(
      path: '/login/student',
      builder: (context, state) => const LoginScreen(role: SessionRole.student),
    ),
    GoRoute(
      path: '/login/counsellor',
      builder: (context, state) =>
          const LoginScreen(role: SessionRole.counsellor),
    ),
    GoRoute(
      path: '/counsellor',
      builder: (context, state) => CounsellorGuard(
        preview: state.uri.queryParameters['preview'] == '1',
        child: CounsellorDashboardScreen(
          preview: state.uri.queryParameters['preview'] == '1',
        ),
      ),
    ),
    GoRoute(
      path: '/counsellor/sessions',
      builder: (context, state) => CounsellorGuard(
        preview: state.uri.queryParameters['preview'] == '1',
        child: const CounsellorSessionsScreen(),
      ),
    ),
    GoRoute(
      path: '/mood-checkin',
      builder: (context, state) =>
          MoodCheckInScreen(initialMood: state.uri.queryParameters['mood']),
    ),
    GoRoute(
      path: '/mood-history',
      builder: (context, state) => const MoodHistoryScreen(),
    ),
    GoRoute(
      path: '/booking',
      builder: (context, state) => const BookingScreen(),
    ),
    GoRoute(
      path: '/appointments',
      builder: (context, state) => const AppointmentsScreen(),
    ),
    GoRoute(
      path: '/resources',
      builder: (context, state) => const ResourcesScreen(),
    ),
    GoRoute(
      path: '/resources/article/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        final article = articleById(id);
        if (article == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Article not found')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('We could not find that article.'),
                  TextButton(
                    onPressed: () => context.go('/resources'),
                    child: const Text('Back to library'),
                  ),
                ],
              ),
            ),
          );
        }
        return ArticleScreen(article: article);
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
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
