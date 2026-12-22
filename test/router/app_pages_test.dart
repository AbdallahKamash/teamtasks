import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoRouteTransitionMixin;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_pages.dart';
import 'package:teamtasks/router/motion.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/fade_through_stack.dart';

import '../helpers/pump_app.dart';

const _phone = TestSizes.phone;
const _wide = Size(900, 700);

final _list = find.text('List', skipOffstage: false);
final _detail = find.text('Detail', skipOffstage: false);

/// A list with a detail pushed over it, made by the app's own page builders.
class _App {
  _App(this.router);

  final GoRouter router;

  static Future<_App> pump(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
    Size size = _phone,
    Locale locale = kEnglish,
    MediaQueryData Function(MediaQueryData data)? media,
  }) async {
    tester.useScreen(size);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => rootPage(
            context,
            state,
            const Scaffold(body: Center(child: Text('List'))),
            entrance: RootEntrance.forward,
          ),
          routes: [
            GoRoute(
              path: 'detail',
              pageBuilder: (context, state) => pushPage(
                context,
                state,
                const Scaffold(
                  body: Column(children: [Text('Detail'), TextField()]),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        locale: locale,
        supportedLocales: const [kEnglish, kArabic],
        localizationsDelegates: kAppLocalizationDelegates,
        theme: AppTheme.light(locale).copyWith(platform: platform),
        builder: (context, child) {
          final data = MediaQuery.of(context);
          return MediaQuery(
            data: media?.call(data) ?? data,
            child: Directionality(
              textDirection: locale == kArabic
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: child!,
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();
    return _App(router);
  }

  Future<void> open(WidgetTester tester, {bool settle = true}) async {
    router.go('/detail');
    await tester.pump();
    await tester.pump();
    if (settle) await tester.pumpAndSettle();
  }

  Route<Object?> routeOf(WidgetTester tester) =>
      ModalRoute.of(tester.element(_detail))!;
}

/// The opacity a widget is drawn with, through every fade around it.
double _opacity(WidgetTester tester, Finder of) => tester
    .widgetList<FadeTransition>(
      find.ancestor(of: of, matching: find.byType(FadeTransition)),
    )
    .fold(1, (all, fade) => all * fade.opacity.value);

double _x(WidgetTester tester, Finder of) => tester.getTopLeft(of).dx;

Future<void> _backGesture(String method, [Map<String, Object?>? arguments]) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          'flutter/backgesture',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          (_) {},
        );

Map<String, Object?> _touch(double progress) => {
  'touchOffset': <double>[5 + 300 * progress, 300],
  'progress': progress,
  'swipeEdge': 0,
};

void main() {
  for (final (locale, sign) in [(kEnglish, 1), (kArabic, -1)]) {
    testWidgets('a push slides both pages along the reading direction: '
        '$locale', (tester) async {
      final app = await _App.pump(tester, locale: locale);
      final list = _x(tester, _list);
      await app.open(tester, settle: false);
      await tester.pump(RouteMotion.axisEnter ~/ 4);
      final detail = _x(tester, _detail);
      expect((list - _x(tester, _list)) * sign, greaterThan(0));
      expect(_opacity(tester, _list) * _opacity(tester, _detail), 0);

      await tester.pumpAndSettle();
      expect((detail - _x(tester, _detail)) * sign, greaterThan(0));
      expect(_opacity(tester, _detail), 1);

      app.router.pop();
      await tester.pumpAndSettle();
      expect(_x(tester, _list), list);
      expect(_opacity(tester, _list), 1);
      expect(_detail, findsNothing);
    });
  }

  testWidgets('a wide window fades, without moving anything', (tester) async {
    final app = await _App.pump(tester, size: _wide);
    final list = _x(tester, _list);
    await app.open(tester, settle: false);
    await tester.pump(RouteMotion.fadeEnter ~/ 2);
    expect(_opacity(tester, _detail), closeTo(0.5, 0.01));
    expect(_opacity(tester, _list), 1);
    expect(_x(tester, _list), list);
    final detail = _x(tester, _detail);
    await tester.pump(RouteMotion.fadeEnter);
    expect(_x(tester, _detail), detail);
    expect(_opacity(tester, _detail), 1);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final size in [_phone, _wide]) {
      final name = '${platform.name}, ${size.width} dp';

      testWidgets('going back is quicker than going there: $name', (
        tester,
      ) async {
        final app = await _App.pump(tester, platform: platform, size: size);
        await app.open(tester);
        final route = app.routeOf(tester) as PageRoute<Object?>;
        expect(
          route.reverseTransitionDuration,
          lessThan(route.transitionDuration),
        );
      });

      for (final (setting, media) in [
        (
          'disableAnimations',
          (MediaQueryData data) => data.copyWith(disableAnimations: true),
        ),
        (
          'reduceMotion',
          (MediaQueryData data) => data.copyWith(reduceMotion: true),
        ),
      ]) {
        testWidgets('$setting leaves a short fade: $name', (tester) async {
          final app = await _App.pump(
            tester,
            platform: platform,
            size: size,
            media: media,
          );
          final list = _x(tester, _list);
          await app.open(tester, settle: false);
          await tester.pump(AppMotion.fast ~/ 2);
          expect(_opacity(tester, _detail), closeTo(0.5, 0.01));
          final detail = _x(tester, _detail);
          expect(_x(tester, _list), list);
          await tester.pump(AppMotion.fast ~/ 2);
          expect(_x(tester, _detail), detail);
          expect(_opacity(tester, _detail), 1);
          await tester.pump(const Duration(milliseconds: 1));
          expect(tester.hasRunningAnimations, isFalse);

          app.router.pop();
          await tester.pump();
          await tester.pump(AppMotion.fast);
          await tester.pump(const Duration(milliseconds: 1));
          expect(_detail, findsNothing);
          expect(tester.hasRunningAnimations, isFalse);
        });
      }
    }

    testWidgets('turning the device keeps what was typed: ${platform.name}', (
      tester,
    ) async {
      final app = await _App.pump(tester, platform: platform);
      await app.open(tester);
      final route = app.routeOf(tester);
      await tester.enterText(find.byType(TextField), 'half-written');
      for (final size in [_wide, _phone]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        app.router.refresh();
        await tester.pumpAndSettle();
        expect(find.text('half-written'), findsOneWidget);
        expect(app.routeOf(tester), same(route));
      }
    });
  }

  group('the back swipe of iOS', () {
    for (final (name, locale, size, media) in [
      ('en', kEnglish, _phone, null),
      ('ar', kArabic, _phone, null),
      ('en, wide', kEnglish, _wide, null),
      (
        'en, reduced motion',
        kEnglish,
        _phone,
        (MediaQueryData data) => data.copyWith(reduceMotion: true),
      ),
    ]) {
      testWidgets(name, (tester) async {
        final app = await _App.pump(
          tester,
          platform: TargetPlatform.iOS,
          locale: locale,
          size: size,
          media: media,
        );
        await app.open(tester);
        expect(
          app.routeOf(tester),
          isA<CupertinoRouteTransitionMixin<Object?>>(),
        );
        final rtl = locale == kArabic;
        final sign = rtl ? -1.0 : 1.0;
        final edge = Offset(rtl ? size.width - 5 : 5, 300);
        final rest = _x(tester, _detail);

        // Not far enough: it comes back.
        var finger = await tester.startGesture(edge);
        await finger.moveBy(Offset(sign * 40, 0));
        await finger.moveBy(Offset(sign * 60, 0));
        await tester.pump();
        expect((_x(tester, _detail) - rest) * sign, greaterThan(30));
        expect(_opacity(tester, _detail), 1);
        await tester.pump(const Duration(seconds: 1));
        await finger.up();
        await tester.pumpAndSettle();
        expect(_x(tester, _detail), rest);

        finger = await tester.startGesture(edge);
        await finger.moveBy(Offset(sign * 40, 0));
        await finger.moveBy(Offset(sign * size.width * 0.7, 0));
        await tester.pump();
        await finger.up();
        await tester.pumpAndSettle();
        expect(_detail, findsNothing);
        expect(_list, findsOneWidget);
      });
    }
  });

  group('the predictive back of Android', () {
    for (final (name, media) in [
      ('moves the page with the finger', null),
      (
        'works with reduced motion',
        (MediaQueryData data) => data.copyWith(disableAnimations: true),
      ),
    ]) {
      testWidgets(name, (tester) async {
        final app = await _App.pump(tester, media: media);
        await app.open(tester);
        final rest = tester.getRect(find.byType(TextField));

        await _backGesture('startBackGesture', _touch(0));
        await tester.pump();
        await _backGesture('updateBackGestureProgress', _touch(0.5));
        await tester.pump();
        expect(
          tester.getRect(find.byType(TextField)).width,
          lessThan(rest.width),
        );
        // The list is there to be seen behind it.
        expect(_opacity(tester, _list), 1);
        await _backGesture('cancelBackGesture');
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byType(TextField)), rest);

        await _backGesture('startBackGesture', _touch(0));
        await _backGesture('updateBackGestureProgress', _touch(0.6));
        await tester.pump();
        await _backGesture('commitBackGesture');
        await tester.pumpAndSettle();
        expect(_detail, findsNothing);
        expect(_opacity(tester, _list), 1);
      });
    }
  });

  group('between destinations', () {
    Widget stack(int index) => FadeThroughStack(
      index: index,
      children: const [Text('List'), Text('Detail')],
    );

    testWidgets('one fades out before the other fades in', (tester) async {
      await tester.pumpApp(stack(0));
      await tester.pumpApp(stack(1), settle: false);
      await tester.pump(RouteMotion.tabSwitch ~/ 5);
      expect(_opacity(tester, _list), inExclusiveRange(0, 1));
      expect(_opacity(tester, _detail), 0);
      await tester.pump(RouteMotion.tabSwitch ~/ 2);
      expect(_opacity(tester, _list), 0);
      expect(_opacity(tester, _detail), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_opacity(tester, _detail), 1);
      expect(find.text('List'), findsNothing);
    });

    testWidgets('reduced motion only fades in, in place', (tester) async {
      final index = ValueNotifier(0);
      addTearDown(index.dispose);
      await tester.pumpApp(
        ValueListenableBuilder(
          valueListenable: index,
          builder: (_, i, _) => stack(i),
        ),
        reducedMotion: true,
      );
      index.value = 1;
      await tester.pump();
      final rect = tester.getRect(find.text('Detail'));
      await tester.pump(AppMotion.fast ~/ 2);
      expect(_opacity(tester, _detail), closeTo(0.5, 0.01));
      expect(tester.getRect(find.text('Detail')), rect);
      await tester.pump(AppMotion.fast ~/ 2);
      expect(_opacity(tester, _detail), 1);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
