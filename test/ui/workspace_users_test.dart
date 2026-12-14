import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/workspace/workspace_users_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_scheme_view_model.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_users_view_model.dart';

void main() {
  group('WorkspaceUsersViewModel & WorkspaceUsersScreen', () {
    final workspace = WorkspaceModel(
      id: 'w1',
      name: 'فريق العمل',
      color: '#7C3AED',
      createdAt: DateTime(2026),
      roles: const {'r_admin': 'مدير', 'r_dev': 'مطور'},
    );

    final members = [
      WorkspaceMemberModel(
        uid: 'u1',
        email: 'admin@team.com',
        displayName: 'خالد المدير',
        roleId: 'r_admin',
        pfp: '',
        joinedAt: DateTime(2026),
      ),
      WorkspaceMemberModel(
        uid: 'u2',
        email: 'sara@team.com',
        displayName: 'سارة المطورة',
        roleId: 'r_dev',
        joinedAt: DateTime(2026),
      ),
    ];

    final allPerms = {
      'r_admin': {for (final k in allPermissionKeys) k: true},
      'r_dev': {'tasks_add': true},
    };

    test('filterMembers filters by query and roleId cleanly', () {
      expect(
        WorkspaceUsersViewModel.filterMembers(
          members,
          query: 'سارة',
          filterRoleId: null,
        ).map((m) => m.uid),
        ['u2'],
      );
      expect(
        WorkspaceUsersViewModel.filterMembers(
          members,
          query: '',
          filterRoleId: 'r_admin',
        ).map((m) => m.uid),
        ['u1'],
      );
      expect(
        WorkspaceUsersViewModel.isLastAdminMember(
          target: members.first,
          members: members,
          rolePermissions: allPerms,
        ),
        isTrue,
      );
    });

    testWidgets(
      'hides invite/edit/delete controls when user lacks people RBAC permissions and supports search/filter',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authStateProvider.overrideWith((_) => Stream.value(null)),
              workspacesProvider.overrideWith((_) => Stream.value([workspace])),
              workspaceMembersProvider(
                'w1',
              ).overrideWith((_) => Stream.value(members)),
              rolePermissionsProvider(
                'w1',
              ).overrideWith((_) => Stream.value(allPerms)),
              currentUserPermissionsProvider.overrideWithValue(
                AsyncData(emptyPermissions()),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: const WorkspaceUsersScreen(workspaceId: 'w1'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Invite card and mutating buttons are hidden for unauthorized viewers.
        expect(find.text('دعوة عضو جديد'), findsNothing);
        expect(find.text('تعديل الدور'), findsNothing);
        expect(find.byTooltip('حذف العضو'), findsNothing);

        // Search filters the live list cleanly.
        await tester.enterText(find.byType(TextField), 'سارة');
        await tester.pump();
        expect(find.text('سارة المطورة'), findsOneWidget);
        expect(find.text('خالد المدير'), findsNothing);

        // Filter button opens role chips.
        await tester.tap(find.text('تصفية'));
        await tester.pump();
        expect(find.text('الكل'), findsOneWidget);
        expect(find.text('بدون مسمى'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows MembersListSkeleton while workspace members are loading',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authStateProvider.overrideWith((_) => Stream.value(null)),
              workspacesProvider.overrideWith((_) => Stream.value([workspace])),
              workspaceMembersProvider(
                'w1',
              ).overrideWith((_) => const Stream.empty()),
              rolePermissionsProvider(
                'w1',
              ).overrideWith((_) => Stream.value(allPerms)),
              currentUserPermissionsProvider.overrideWithValue(
                AsyncData(emptyPermissions()),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: const WorkspaceUsersScreen(workspaceId: 'w1'),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(MembersListSkeleton), findsOneWidget);
      },
    );
  });
}
