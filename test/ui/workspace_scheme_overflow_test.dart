import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/workspace/edit_workspace_scheme_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_scheme_view_model.dart';

void main() {
  group('EditWorkspaceSchemeScreen & WorkspaceSchemeViewModel', () {
    final workspace = WorkspaceModel(
      id: 'w1',
      name: 'شركة النخبة',
      color: '#7C3AED',
      createdAt: DateTime(2026),
      roles: const {
        'r_admin': 'المدير العام',
        'r_lead': 'قائد الفريق',
        'r_dev': 'مطور واجهات',
      },
      scheme: const {'r_lead': 'r_admin', 'r_dev': 'r_lead'},
    );

    final fullPerms = {
      for (final key in allPermissionKeys) key: true,
    };

    testWidgets(
      'expanded role card renders at 320px width and 1.5x text scale without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 720);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              rolePermissionsProvider('w1').overrideWith(
                (_) => Stream.value({
                  'r_admin': fullPerms,
                  'r_lead': {'tasks_add': true},
                  'r_dev': {'tasks_add': false},
                }),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.5)),
                child: child!,
              ),
              home: EditWorkspaceSchemeScreen(workspace: workspace),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Expand 'مطور واجهات' to expose dropdown, SwitchListTile, and all 5 permission groups.
        await tester.tap(find.text('مطور واجهات'));
        await tester.pumpAndSettle();

        expect(find.text('تحديد الكل (أدمن)'), findsOneWidget);
        expect(find.text('المهام'), findsOneWidget);
        expect(find.text('مساحة العمل'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'blocks N-node circular hierarchy and refuses removing last admin role',
      () async {
        final container = ProviderContainer(
          overrides: [
            rolePermissionsProvider('w1').overrideWith(
              (_) => Stream.value({'r_admin': fullPerms}),
            ),
          ],
        );
        addTearDown(container.dispose);

        final provider = workspaceSchemeViewModelProvider(workspace);
        final keepAlive = container.listen(provider, (_, _) {});
        addTearDown(keepAlive.close);
        await container.read(provider.notifier).loadPermissions();

        // Trying to assign r_admin under r_dev creates 3-node cycle r_admin -> r_dev -> r_lead -> r_admin.
        container.read(provider.notifier).setManager('r_admin', 'r_dev');
        expect(container.read(provider).scheme['r_admin'], isNull);

        // Removing the sole full-admin role must be refused synchronously before network calls.
        await container.read(provider.notifier).removeRole('r_admin');
        expect(container.read(provider).roles.containsKey('r_admin'), isTrue);
      },
    );

    testWidgets('shows FormDetailSkeleton while role permissions load', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rolePermissionsProvider('w1').overrideWith(
              (_) => const Stream.empty(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: EditWorkspaceSchemeScreen(workspace: workspace),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(FormDetailSkeleton), findsOneWidget);
    });
  });
}
