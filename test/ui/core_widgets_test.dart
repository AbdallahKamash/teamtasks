import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/components/my_textfield.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/no_workspace_view.dart';

Widget _wrap(
  Widget child, {
  bool disableAnimations = false,
  Locale locale = const Locale('ar'),
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: kAppLocalizationDelegates,
    theme: AppTheme.light,
    builder: (context, inner) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: disableAnimations),
      child: AppToastHost(child: Scaffold(body: inner)),
    ),
    home: child,
  );
}

void main() {
  group('Core UI widgets', () {
    testWidgets(
      'AppAvatar renders uppercase initial when URL is empty or invalid',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Column(
              children: [
                AppAvatar(name: 'abdallah', imageUrl: ''),
                AppAvatar(name: 'سارة', imageUrl: 'not-a-valid-url'),
              ],
            ),
          ),
        );

        expect(find.text('A'), findsOneWidget);
        expect(find.text('س'), findsOneWidget);
        expect(find.byType(Image), findsNothing);
      },
    );

    testWidgets(
      'AppPrimaryButton disables taps and shows spinner while loading',
      (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          _wrap(
            AppPrimaryButton(
              label: 'حفظ',
              isLoading: true,
              onPressed: () => taps++,
            ),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.tap(find.byType(FilledButton));
        expect(taps, 0);
      },
    );

    testWidgets('AppBackButton exposes tooltip and invokes callback', (
      tester,
    ) async {
      var popped = false;
      await tester.pumpWidget(
        _wrap(AppBackButton(onPressed: () => popped = true)),
      );

      expect(find.byTooltip('رجوع'), findsOneWidget);
      await tester.tap(find.byType(IconButton));
      expect(popped, isTrue);
    });

    testWidgets('NoWorkspaceView renders CTA and invokes callback', (
      tester,
    ) async {
      var created = false;
      await tester.pumpWidget(
        _wrap(NoWorkspaceView(onCreateWorkspace: () => created = true)),
      );

      expect(find.text('لا توجد مساحة عمل بعد'), findsOneWidget);
      await tester.tap(find.text('إنشاء مساحة عمل'));
      expect(created, isTrue);
    });

    testWidgets(
      'MyTextField password toggle updates tooltip and obscure state',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const MyTextField(hintText: 'كلمة المرور', fieldType: .password),
            disableAnimations: true,
          ),
        );

        expect(find.byTooltip('إظهار كلمة المرور'), findsOneWidget);
        await tester.tap(find.byTooltip('إظهار كلمة المرور'));
        await tester.pump();
        expect(find.byTooltip('إخفاء كلمة المرور'), findsOneWidget);
      },
    );

    testWidgets('MyTextField keeps BiDi email alignment clean in RTL and LTR', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const MyTextField(hintText: 'البريد', fieldType: .email)),
      );
      final rtlEmail = tester.widget<TextField>(find.byType(TextField));
      expect(rtlEmail.textDirection, TextDirection.ltr);
      expect(rtlEmail.textAlign, TextAlign.right);
      expect(rtlEmail.decoration?.hintTextDirection, TextDirection.rtl);

      await tester.pumpWidget(
        _wrap(
          const MyTextField(hintText: 'Email', fieldType: .email),
          locale: const Locale('en'),
        ),
      );
      final ltrEmail = tester.widget<TextField>(find.byType(TextField));
      expect(ltrEmail.textDirection, TextDirection.ltr);
      expect(ltrEmail.textAlign, TextAlign.left);
      expect(ltrEmail.decoration?.hintTextDirection, TextDirection.ltr);
    });

    testWidgets(
      'AppToastHost renders with reduced motion and dismisses cleanly',
      (tester) async {
        await tester.pumpWidget(
          _wrap(const SizedBox(), disableAnimations: true),
        );

        Toast.success('تم الحفظ', message: 'تم تحديث البيانات');
        await tester.pump();
        expect(find.text('تم الحفظ'), findsOneWidget);

        Toast.dismissAll();
        await tester.pumpAndSettle();
        expect(find.text('تم الحفظ'), findsNothing);
      },
    );

    test(
      'DisplayFormatters & orPlaceholder guard null, literal null, and blank text',
      () {
        String? missing;
        final String literalNull = 'null';
        final String valid = '  فريق التصميم  ';

        expect(missing.orPlaceholder(), '-');
        expect(literalNull.orPlaceholder('غير محدد'), 'غير محدد');
        expect('   '.orPlaceholder(), '-');
        expect(valid.orPlaceholder(), 'فريق التصميم');

        final now = DateTime(2026, 4, 10, 12, 30);
        expect(
          DisplayFormatters.formatRelative(
            now.subtract(const Duration(minutes: 5)),
            now: now,
          ),
          'منذ 5 دقيقة',
        );
        expect(DisplayFormatters.formatDate(now), '2026/04/10');
        expect(DisplayFormatters.formatCount(1250), '1,250');
      },
    );

    test('AppHaptics helpers execute safely in test environment', () async {
      await AppHaptics.selection();
      await AppHaptics.light();
      await AppHaptics.medium();
    });

    testWidgets(
      'AppAvatar reserves explicit bounds and shows broken icon fallback on HTTP failure',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            const Center(
              child: AppAvatar(
                name: 'عبدالله',
                imageUrl: 'https://example.com/avatar.png',
                radius: 30,
              ),
            ),
          ),
        );
        final box = tester.getSize(find.byType(AppAvatar));
        expect(box, const Size(60, 60));

        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      },
    );
  });
}
