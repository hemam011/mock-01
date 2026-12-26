import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'app_router.dart';
import 'data/app_database.dart';
import 'state/launch_state.dart';
import 'state/session_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // sqflite uses the native Android plugin; on web it uses SQLite via WASM.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  // Open the local SQLite store and perform any one-time legacy migration
  // before the first screen reads appointments, moods or availability.
  try {
    await AppDatabase.instance.database;
  } catch (e) {
    debugPrint('CalmCampus database initialisation failed: $e');
  }
  await loadOnboardingCompleted();
  await loadSession();
  runApp(const ProviderScope(child: CalmCampusApp()));
}

class CalmCampusApp extends StatefulWidget {
  const CalmCampusApp({super.key});

  @override
  State<CalmCampusApp> createState() => _CalmCampusAppState();
}

class _CalmCampusAppState extends State<CalmCampusApp> {
  late final GoRouter _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CalmCampus',
      theme: AppTheme.light,
      routerConfig: _router,
      builder: (context, child) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth < 760
              ? constraints.maxWidth
              : 760.0;
          return SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Align(
              alignment: Alignment.topCenter,
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(size: Size(width, constraints.maxHeight)),
                child: SizedBox(
                  width: width,
                  height: constraints.maxHeight,
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
