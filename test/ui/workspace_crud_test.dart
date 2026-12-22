import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/permissions_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/home/workspace_settings.dart';
import 'package:teamtasks/screens/workspace/add_workspace_screen.dart';
import 'package:teamtasks/screens/workspace/delete_confirmation_dialog.dart';
import 'package:teamtasks/screens/workspace/edit_workspace_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/no_workspace_view.dart';
import 'package:teamtasks/ui/features/workspace/view_models/edit_workspace_view_model.dart';

void main() {
  group('WorkspaceSettings, Add/EditWorkspaceScreen & DeleteConfirmationDialog', () {
    final workspace = WorkspaceModel(
      id: 'w1',
      name: 'فريق التصميم',
      color: '#7C3AED',
      description: 'وصف قصير',
      createdAt: DateTime(2026),
    );

    testWidgets(
      'WorkspaceSettings renders NoWorkspaceView when no workspace selected',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [selectedWorkspaceProvider.overrideWithValue(null)],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: const Scaffold(body: WorkspaceSettings()),
            ),
          ),
        );

        expect(find.byType(NoWorkspaceView), findsOneWidget);
      },
    );

    testWidgets(
      'WorkspaceSettings gates buttons by permissions and renders Add/Edit screens without overflow',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              selectedWorkspaceProvider.overrideWithValue(workspace),
              currentUserPermissionsProvider.overrideWithValue(
                AsyncData(
                  Permissions(
                    workspace: WorkspacePermissions(edit: false, delete: false),
                    tasks: TasksPermissions(
                      add: true,
                      edit: false,
                      delete: false,
                    ),
                    messages: MessagesPermissions(
                      add: false,
                      edit: false,
                      delete: false,
                    ),
                    roles: RolesPermissions(
                      add: false,
                      edit: false,
                      delete: false,
                    ),
                    people: PeoplePermissions(
                      add: true,
                      edit: false,
                      delete: false,
                    ),
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: const Scaffold(body: WorkspaceSettings()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تعديل مساحة العمل'), findsNothing);
        expect(find.text('تعديل الهيكل التنظيمي'), findsNothing);
        expect(find.text('الأعضاء والصلاحيات'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'EditWorkspaceScreen renders delete CTA and preview without overflow',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserPermissionsProvider.overrideWithValue(
                AsyncData(
                  Permissions(
                    workspace: WorkspacePermissions(edit: true, delete: true),
                    tasks: TasksPermissions(
                      add: true,
                      edit: true,
                      delete: true,
                    ),
                    messages: MessagesPermissions(
                      add: true,
                      edit: true,
                      delete: true,
                    ),
                    roles: RolesPermissions(
                      add: true,
                      edit: true,
                      delete: true,
                    ),
                    people: PeoplePermissions(
                      add: true,
                      edit: true,
                      delete: true,
                    ),
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: EditWorkspaceScreen(workspace: workspace),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تعديل مساحة العمل'), findsOneWidget);
        expect(find.text('حذف مساحة العمل'), findsOneWidget);
        final editScroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(
          editScroll.keyboardDismissBehavior,
          ScrollViewKeyboardDismissBehavior.onDrag,
        );
        expect(
          tester
              .widget<TextField>(find.byType(TextField).first)
              .textInputAction,
          TextInputAction.next,
        );
        expect(
          tester.widget<TextField>(find.byType(TextField).last).textInputAction,
          TextInputAction.done,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('AddWorkspaceScreen renders form and color picker cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: kAppLocalizationDelegates,
            theme: AppTheme.light,
            home: const AddWorkspaceScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إضافة مساحة عمل'), findsOneWidget);
      final addScroll = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(
        addScroll.keyboardDismissBehavior,
        ScrollViewKeyboardDismissBehavior.onDrag,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).first).textInputAction,
        TextInputAction.next,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'DeleteConfirmationDialog enables confirm only when workspace name matches',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: kAppLocalizationDelegates,
            theme: AppTheme.light,
            home: const Scaffold(
              body: DeleteConfirmationDialog(workspaceName: 'المشروع'),
            ),
          ),
        );

        final btnBefore = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'حذف نهائي'),
        );
        expect(btnBefore.onPressed, isNull);

        await tester.enterText(find.byType(TextField), 'المشروع');
        await tester.pump();

        final btnAfter = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'حذف نهائي'),
        );
        expect(btnAfter.onPressed, isNotNull);
      },
    );

    test(
      'EditWorkspaceViewModel rejects invalid logoUrl before hitting Firestore',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(
          editWorkspaceViewModelProvider(workspace).notifier,
        );
        final saved = await notifier.save(
          name: 'فريق التصميم',
          description: '',
          logoUrl: 'ftp://bad-scheme.com/a.png',
        );
        expect(saved.ok, isFalse);
      },
    );
  });
}
