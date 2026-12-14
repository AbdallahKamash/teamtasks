import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/unsaved_changes_guard.dart';

void main() {
  group('authRedirect & AppRoutes', () {
    test('signed-out users stay on public paths and redirect elsewhere', () {
      for (final path in kPublicPaths) {
        expect(
          authRedirect(
            location: path,
            signedIn: false,
            verified: false,
            signingOut: false,
            holdingLogin: false,
          ),
          isNull,
        );
      }

      expect(
        authRedirect(
          location: AppRoutes.home,
          signedIn: false,
          verified: false,
          signingOut: false,
          holdingLogin: false,
        ),
        AppRoutes.launch,
      );
      expect(
        authRedirect(
          location: AppRoutes.taskDetail('t1'),
          signedIn: false,
          verified: false,
          signingOut: false,
          holdingLogin: false,
        ),
        AppRoutes.launch,
      );
    });

    test(
      'signed-in unverified users land on /verify unless held or signing out',
      () {
        expect(
          authRedirect(
            location: AppRoutes.home,
            signedIn: true,
            verified: false,
            signingOut: false,
            holdingLogin: false,
          ),
          AppRoutes.verify,
        );
        expect(
          authRedirect(
            location: AppRoutes.auth,
            signedIn: true,
            verified: false,
            signingOut: false,
            holdingLogin: true,
          ),
          isNull,
        );
        expect(
          authRedirect(
            location: AppRoutes.verify,
            signedIn: true,
            verified: false,
            signingOut: true,
            holdingLogin: false,
          ),
          AppRoutes.launch,
        );
      },
    );

    test(
      'signed-in verified users leave public/verify paths and stay on deep routes',
      () {
        expect(
          authRedirect(
            location: AppRoutes.launch,
            signedIn: true,
            verified: true,
            signingOut: false,
            holdingLogin: false,
          ),
          AppRoutes.home,
        );
        expect(
          authRedirect(
            location: AppRoutes.verify,
            signedIn: true,
            verified: true,
            signingOut: false,
            holdingLogin: false,
          ),
          AppRoutes.home,
        );
        expect(
          authRedirect(
            location: AppRoutes.taskDetail('t1'),
            signedIn: true,
            verified: true,
            signingOut: false,
            holdingLogin: false,
          ),
          isNull,
        );
      },
    );

    test('AppRoutes parameterized builders produce canonical paths', () {
      expect(AppRoutes.taskDetail('abc'), '/tasks/abc');
      expect(AppRoutes.editTask('abc'), '/tasks/abc/edit');
      expect(AppRoutes.editWorkspace('w1'), '/workspace/w1/edit');
      expect(AppRoutes.editWorkspaceScheme('w1'), '/workspace/w1/scheme');
      expect(AppRoutes.workspaceUsers('w1'), '/workspace/w1/members');
      expect(AppRoutes.invitationDetail('inv1'), '/invitations/inv1');
    });

    test(
      'AppRoutes.titleForLocation maps static and parameterized routes to Arabic titles',
      () {
        expect(AppRoutes.titleForLocation(AppRoutes.home), 'مهامي · TeamTasks');
        expect(
          AppRoutes.titleForLocation(AppRoutes.notifications),
          'التنبيهات · TeamTasks',
        );
        expect(
          AppRoutes.titleForLocation(AppRoutes.taskDetail('t1')),
          'تفاصيل المهمة · TeamTasks',
        );
        expect(
          AppRoutes.titleForLocation(AppRoutes.editTask('t1')),
          'تعديل المهمة · TeamTasks',
        );
        expect(
          AppRoutes.titleForLocation(AppRoutes.workspaceUsers('w1')),
          'الأعضاء · TeamTasks',
        );
        expect(AppRoutes.titleForLocation('/unknown'), 'TeamTasks');
      },
    );
  });

  group('UnsavedChangesGuard', () {
    testWidgets('prompts before discarding when hasUnsavedChanges is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: AppTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const UnsavedChangesGuard(
                        hasUnsavedChanges: true,
                        child: Scaffold(body: Text('Edit Form')),
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Form'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('تجاهل التغييرات؟'), findsOneWidget);

      await tester.tap(find.text('البقاء'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Form'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('مغادرة'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Form'), findsNothing);
    });
  });
}
