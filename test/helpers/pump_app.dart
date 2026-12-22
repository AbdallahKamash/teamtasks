import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';

/// Locales every component and screen is tested in.
const kEnglish = Locale('en');
const kArabic = Locale('ar');

/// Logical sizes used across the suite. Widths follow the window classes in
/// `docs/design/IDENTITY.md`.
abstract final class TestSizes {
  /// The narrowest phone the app supports.
  static const smallPhone = Size(360, 740);
  static const phone = Size(412, 915);
  static const tablet = Size(840, 1180);
  static const desktop = Size(1280, 900);
}

/// Wraps [child] the way the real app does: Mistara theme, both localisation
/// delegates, a [ProviderScope], and a [Scaffold] unless [scaffold] is false.
///
/// Use it for anything that is not a full routed screen.
///
/// [reducedMotion] is Android's "remove animations", [iosReducedMotion] the
/// "reduce motion" of iOS. `AppMotion.reduced` is true for either.
Widget testApp(
  Widget child, {
  Locale locale = kEnglish,
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool reducedMotion = false,
  bool iosReducedMotion = false,
  bool scaffold = true,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: kAppLocalizationDelegates,
      theme: brightness == Brightness.light
          ? AppTheme.light(locale)
          : AppTheme.dark(locale),
      builder: (context, inner) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reducedMotion,
          reduceMotion: iosReducedMotion,
        ),
        child: inner!,
      ),
      home: scaffold ? Scaffold(body: child) : child,
    ),
  );
}

extension PumpApp on WidgetTester {
  /// Sets the logical screen [size] for this test and restores it afterwards.
  void useScreen(Size size) {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
  }

  /// Pumps [child] inside [testApp] and settles.
  Future<void> pumpApp(
    Widget child, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    bool reducedMotion = false,
    bool iosReducedMotion = false,
    bool scaffold = true,
    Size? size,
    List<Override> overrides = const [],
    bool settle = true,
  }) async {
    if (size != null) useScreen(size);
    await pumpWidget(
      testApp(
        child,
        locale: locale,
        brightness: brightness,
        textScale: textScale,
        reducedMotion: reducedMotion,
        iosReducedMotion: iosReducedMotion,
        scaffold: scaffold,
        overrides: overrides,
      ),
    );
    if (settle) {
      await pumpAndSettle();
    } else {
      await pump();
    }
  }
}

/// The four theme and direction combinations a component must survive.
const kThemeMatrix = <({Locale locale, Brightness brightness, String name})>[
  (locale: kEnglish, brightness: Brightness.light, name: 'en light'),
  (locale: kEnglish, brightness: Brightness.dark, name: 'en dark'),
  (locale: kArabic, brightness: Brightness.light, name: 'ar light'),
  (locale: kArabic, brightness: Brightness.dark, name: 'ar dark'),
];

/// Asserts the accessibility guidelines every interactive widget must meet:
/// 48 dp tap targets, labelled tap targets and text contrast.
Future<void> expectMeetsA11yGuidelines(WidgetTester tester) async {
  final handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  handle.dispose();
}

/// Fails the test if a layout overflow or any other framework error was
/// reported while pumping.
void expectNoLayoutErrors(WidgetTester tester) {
  expect(tester.takeException(), isNull);
}
