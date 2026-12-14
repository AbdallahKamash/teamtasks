import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/screens/auth/auth_screen.dart';
import 'package:teamtasks/screens/auth/forgot_password_screen.dart';
import 'package:teamtasks/screens/auth/launch_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/language_toggle_button.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

Widget _wrapAuth(
  Widget child, {
  Size size = const Size(375, 800),
  EdgeInsets viewInsets = EdgeInsets.zero,
  Locale locale = const Locale('ar'),
  SharedPreferences? prefs,
}) {
  return ProviderScope(
    overrides: [
      if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final effectiveLocale = prefs != null
            ? ref.watch(effectiveLocaleProvider)
            : locale;
        return MediaQuery(
          data: MediaQueryData(
            size: size,
            viewInsets: viewInsets,
            disableAnimations: true,
          ),
          child: MaterialApp(
            locale: effectiveLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: kAppLocalizationDelegates,
            theme: AppTheme.light,
            builder: (context, inner) => AppToastHost(child: inner!),
            home: child,
          ),
        );
      },
    ),
  );
}

void main() {
  group('Auth screens responsive & copy', () {
    testWidgets('LaunchScreen fits 375x800 and 667x375 landscape cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(667, 375);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrapAuth(const LaunchScreen(), size: const Size(667, 375)),
      );
      expect(find.text('TeamTasks'), findsOneWidget);
      expect(find.text('ابدأ الآن'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'AuthScreen fixes Arabic copy, bottom-anchors form, toggles mode, and scrolls when keyboard opens',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          SharedPrefKeys.localeMode: 'ar',
        });
        final prefs = await SharedPreferences.getInstance();

        tester.view.physicalSize = const Size(375, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(_wrapAuth(const AuthScreen(), prefs: prefs));

        final authScroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(authScroll.reverse, isTrue);
        expect(
          authScroll.keyboardDismissBehavior,
          ScrollViewKeyboardDismissBehavior.onDrag,
        );

        expect(find.text('مرحبًا بعودتك'), findsOneWidget);
        // Verify the form is anchored at the bottom of the viewport.
        expect(
          tester.getBottomLeft(find.text('ليس لديك حساب؟')).dy,
          greaterThan(500),
        );
        expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
        expect(find.textContaining('لديك ليس'), findsNothing);

        // Toggle to Sign Up
        await tester.tap(find.text('أنشئ حسابك'));
        await tester.pumpAndSettle();

        expect(find.text('إنشاء حساب'), findsNWidgets(2)); // heading + button
        expect(find.text('أنشئ حسابك لإدارة مهام فريقك'), findsOneWidget);
        expect(find.text('لديك حساب بالفعل؟'), findsOneWidget);

        // Submit empty sign up triggers toast warning without crash
        await tester.tap(find.widgetWithText(FilledButton, 'إنشاء حساب'));
        await tester.pump();
        expect(find.text('حقول ناقصة'), findsOneWidget);
        expect(find.textContaining('أكمل:'), findsOneWidget);

        Toast.dismissAll();
        await tester.pumpAndSettle();

        // With a 340px keyboard open on a compact screen, all fields remain reachable via scroll.
        await tester.pumpWidget(
          _wrapAuth(
            const AuthScreen(),
            prefs: prefs,
            viewInsets: const EdgeInsets.only(bottom: 340),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('الاسم بالكامل'));
        await tester.ensureVisible(
          find.widgetWithText(FilledButton, 'إنشاء حساب'),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AuthScreen switches dynamically between Arabic RTL and English LTR and fits 900px card',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          SharedPrefKeys.localeMode: 'ar',
        });
        final prefs = await SharedPreferences.getInstance();

        tester.view.physicalSize = const Size(900, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          _wrapAuth(
            const AuthScreen(),
            size: const Size(900, 760),
            prefs: prefs,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('مرحبًا بعودتك'), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.text('مرحبًا بعودتك'))),
          TextDirection.rtl,
        );

        // Tap quick language toggle pill to switch live to English LTR
        await tester.tap(find.byType(LanguageToggleButton));
        await tester.pumpAndSettle();

        expect(find.text('Welcome back'), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.text('Welcome back'))),
          TextDirection.ltr,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'password fields ask for a saved password on sign-in and a new one on '
      'sign-up',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          SharedPrefKeys.localeMode: 'ar',
        });
        final prefs = await SharedPreferences.getInstance();
        tester.view.physicalSize = const Size(375, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        Iterable<String> hints() => tester
            .widgetList<TextField>(find.byType(TextField))
            .expand((f) => f.autofillHints ?? const <String>[]);

        await tester.pumpWidget(_wrapAuth(const AuthScreen(), prefs: prefs));
        await tester.pumpAndSettle();
        expect(hints(), contains(AutofillHints.password));
        expect(hints(), isNot(contains(AutofillHints.newPassword)));

        await tester.tap(find.text('أنشئ حسابك'));
        await tester.pumpAndSettle();
        expect(
          hints().where((h) => h == AutofillHints.newPassword),
          hasLength(2),
        );
        expect(hints(), isNot(contains(AutofillHints.password)));
      },
    );

    testWidgets('ForgotPasswordScreen fits landscape without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(667, 375);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrapAuth(const ForgotPasswordScreen(), size: const Size(667, 375)),
      );
      await tester.pump();
      expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
      expect(find.text('إرسال الرابط'), findsOneWidget);

      final scrollView = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(
        scrollView.keyboardDismissBehavior,
        ScrollViewKeyboardDismissBehavior.onDrag,
      );
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.autofocus, isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
