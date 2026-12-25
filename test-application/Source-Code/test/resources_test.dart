import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calm_campus/data/wellness_resources.dart';
import 'package:calm_campus/main.dart';
import 'package:calm_campus/screens/article_screen.dart';
import 'package:calm_campus/screens/resources_screen.dart';
import 'package:calm_campus/state/launch_state.dart';
import 'package:calm_campus/state/session_state.dart';
import 'package:calm_campus/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    splashCompleted.value = true;
    onboardingCompleted.value = true;
    // No login at all: the library must be readable without a session.
    sessionProfile.value = null;
  });

  Future<void> pumpLibrary(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ResourcesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpRoutedLibrary(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/resources',
      routes: [
        GoRoute(
          path: '/resources',
          builder: (context, state) => const ResourcesScreen(),
        ),
        GoRoute(
          path: '/resources/article/:id',
          builder: (context, state) {
            final article = articleById(state.pathParameters['id'] ?? '');
            return article == null
                ? const Scaffold(body: Text('Not found'))
                : ArticleScreen(article: article);
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollToAndTap(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('library is open without login and covers all four topics', (
    tester,
  ) async {
    await pumpLibrary(tester);

    expect(sessionProfile.value, isNull);
    expect(find.text('Wellness library'), findsOneWidget);
    expect(find.textContaining('no login'), findsWidgets);
    expect(find.text('Articles for you'), findsOneWidget);
    expect(find.textContaining('8 articles'), findsOneWidget);

    // Four topic categories plus All.
    expect(find.byKey(const Key('resource-category-all')), findsOneWidget);
    expect(find.byKey(const Key('resource-category-stress')), findsOneWidget);
    expect(
      find.byKey(const Key('resource-category-examAnxiety')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('resource-category-relationships')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('resource-category-selfCare')), findsOneWidget);

    // No identity collection.
    expect(find.byType(TextFormField), findsNothing);
    expect(find.textContaining('Student ID'), findsNothing);

    // Each category shows its articles.
    await scrollToAndTap(
      tester,
      find.byKey(const Key('resource-category-stress')),
    );
    expect(find.text('Stress articles'), findsOneWidget);
    expect(find.textContaining('2 articles'), findsOneWidget);
    expect(
      find.byKey(const Key('article-card-grounding-when-overwhelmed')),
      findsOneWidget,
    );

    await scrollToAndTap(
      tester,
      find.byKey(const Key('resource-category-examAnxiety')),
    );
    expect(find.text('Exam anxiety articles'), findsOneWidget);
    expect(find.textContaining('2 articles'), findsOneWidget);
    expect(
      find.byKey(const Key('article-card-before-the-exam')),
      findsOneWidget,
    );

    await scrollToAndTap(
      tester,
      find.byKey(const Key('resource-category-relationships')),
    );
    expect(find.text('Relationships articles'), findsOneWidget);
    expect(
      find.byKey(const Key('article-card-gentle-boundaries')),
      findsOneWidget,
    );

    await scrollToAndTap(
      tester,
      find.byKey(const Key('resource-category-selfCare')),
    );
    expect(find.text('Self-care articles'), findsOneWidget);
    expect(
      find.byKey(const Key('article-card-rest-without-guilt')),
      findsOneWidget,
    );
  });

  testWidgets('search and article reading work without logging in', (
    tester,
  ) async {
    await pumpRoutedLibrary(tester);

    await scrollToAndTap(tester, find.byKey(const Key('resource-search')));
    await tester.enterText(find.byKey(const Key('resource-search')), 'exam');
    await tester.pumpAndSettle();
    expect(find.textContaining('2 articles'), findsOneWidget);
    expect(
      find.byKey(const Key('article-card-before-the-exam')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('article-card-during-the-exam')),
      findsOneWidget,
    );

    await scrollToAndTap(
      tester,
      find.byKey(const Key('article-card-before-the-exam')),
    );
    expect(find.byKey(const Key('article-title')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('article-title'))).data,
      'Before the exam: settling your nervous system',
    );
    expect(find.text('A racing heart is not a failure'), findsOneWidget);
    expect(find.text('Try this today'), findsOneWidget);
    expect(find.byKey(const Key('article-try-this')), findsOneWidget);
    expect(find.text('No login required'), findsOneWidget);

    await scrollToAndTap(tester, find.text('Back to library'));
    expect(find.text('Wellness library'), findsOneWidget);

    // Clear search and check no-results recovery.
    await scrollToAndTap(tester, find.byKey(const Key('resource-search')));
    await tester.enterText(
      find.byKey(const Key('resource-search')),
      'zzzznotfound',
    );
    await tester.pumpAndSettle();
    expect(find.text('No articles match that search'), findsOneWidget);
    await scrollToAndTap(
      tester,
      find.byKey(const Key('resource-clear-filters')),
    );
    expect(find.textContaining('8 articles'), findsOneWidget);
  });

  testWidgets('dashboard links open the anonymous library and article reader', (
    tester,
  ) async {
    sessionProfile.value = const SessionProfile(role: SessionRole.anonymous);
    await pumpLibrary(tester);
    await tester.pumpWidget(const ProviderScope(child: CalmCampusApp()));
    await tester.pumpAndSettle();

    await scrollToAndTap(tester, find.text('Wellness library'));
    expect(find.text('Wellness library'), findsOneWidget);

    await scrollToAndTap(
      tester,
      find.byKey(const Key('article-card-gentle-boundaries')),
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('article-title'))).data,
      'Setting gentle boundaries with friends',
    );

    await scrollToAndTap(
      tester,
      find.byKey(const Key('article-book-counselling')),
    );
    expect(find.text('Book counselling'), findsOneWidget);
  });
}
