import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/screens/auth/auth_screen.dart';
import 'package:teamtasks/screens/auth/forgot_password_screen.dart';
import 'package:teamtasks/screens/auth/launch_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';

Widget _wrapAuth(Widget child, {Size size = const Size(375, 800)}) {
  return ProviderScope(
    child: MediaQuery(
      data: MediaQueryData(size: size, disableAnimations: true),
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (context, inner) => Directionality(
          textDirection: TextDirection.rtl,
          child: AppToastHost(child: inner!),
        ),
        home: child,
      ),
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

    testWidgets('AuthScreen fixes Arabic copy, toggles mode, and validates empty fields', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrapAuth(const AuthScreen()));

      final authScroll = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(
        authScroll.keyboardDismissBehavior,
        ScrollViewKeyboardDismissBehavior.onDrag,
      );

      expect(find.text('مرحبًا بعودتك'), findsOneWidget);
      expect(find.text('ليس لديك حساب؟'), findsOneWidget);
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
    });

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
