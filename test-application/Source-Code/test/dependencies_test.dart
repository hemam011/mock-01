import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

void main() {
  test('navigation, database, state management and chart packages resolve',
      () {
    // Navigation
    expect(GoRouter.new, isA<Function>());

    // Database (native plugin is registered at app runtime, not in pure Dart tests;
    // on web main() selects the WASM-backed factory before runApp)
    expect(Database, isNotNull);
    expect(p.join('data', 'calm_campus.db'),
        'data${p.separator}calm_campus.db');
    if (kIsWeb) {
      expect(databaseFactoryFfiWeb, isNotNull);
    }

    // State management
    expect(const ProviderScope(child: SizedBox()), isA<ProviderScope>());

    // Charts
    expect(LineChartData(lineBarsData: const []), isA<LineChartData>());
  });
}
