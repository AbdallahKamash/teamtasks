import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/main.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';

void main() {
  testWidgets('a failed start says so and can be tried again', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.localeTestValue = const Locale('en');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    var attempts = 0;
    await startApp(
      initialize: () async {
        if (++attempts < 3) throw StateError('no Firebase');
      },
      buildApp: (_) => const Text('app', textDirection: TextDirection.ltr),
    );
    await tester.pump();
    expect(find.text("Can't start TeamTasks"), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    // Still failing: the button can be pressed again.
    expect(tester.widget<TTButton>(find.byType(TTButton)).onPressed, isNotNull);
    expect(find.text("Can't start TeamTasks"), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    // runApp attaches the new root from a timer.
    await tester.pump(const Duration(seconds: 1));
    expect(attempts, 3);
    expect(find.text('app'), findsOneWidget);
  });

  test('uncaught errors are handled, and debug keeps the red screen', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final onFlutterError = FlutterError.onError;
    final onError = PlatformDispatcher.instance.onError;
    final builder = ErrorWidget.builder;
    addTearDown(() {
      FlutterError.onError = onFlutterError;
      PlatformDispatcher.instance.onError = onError;
    });
    installErrorHandlers();
    expect(
      PlatformDispatcher.instance.onError?.call(
        StateError('x'),
        StackTrace.empty,
      ),
      isTrue,
    );
    expect(ErrorWidget.builder, builder);
  });
}
