import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_actions.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_details.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_edits_bar.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_permissions.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

/// One role: its name, who it reports to and what it may do. Works on the
/// draft of the roles screen below it, and closes when the role is gone.
class RolePage extends ConsumerWidget {
  const RolePage({super.key, required this.workspaceId, required this.roleId});

  final String workspaceId;
  final String roleId;

  static Future<void> open(
    BuildContext context, {
    required String workspaceId,
    required String roleId,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RolePage(workspaceId: workspaceId, roleId: roleId),
    ),
  );

  static void _close(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    // A dialog may lie on top of this page.
    route.isCurrent
        ? Navigator.of(context).pop()
        : Navigator.of(context).removeRoute(route);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = rolesEditorViewModelProvider(workspaceId);
    final state = ref.watch(provider.select(RolesOutline.new)).state;
    ref.listen(provider.select((s) => s.setup.roles.containsKey(roleId)), (
      _,
      exists,
    ) {
      if (!exists) _close(context);
    });
    if (!state.setup.roles.containsKey(roleId)) return const Scaffold();

    final margin = AppBreakpoints.margin(context);
    return Scaffold(
      appBar: TTTopBar.small(
        title: roleName(l10n, state, roleId),
        reading: true,
      ),
      bottomNavigationBar: RoleEditsBar(workspaceId: workspaceId),
      body: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            bottom: AppSpace.x10 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: Column(
            children: [
              RoleNotices(workspaceId: workspaceId),
              TTPage(
                padded: false,
                reading: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        AppSpace.x2,
                        margin,
                        AppSpace.x6,
                      ),
                      child: RoleDetails(
                        workspaceId: workspaceId,
                        roleId: roleId,
                      ),
                    ),
                    RolePermissions(workspaceId: workspaceId, roleId: roleId),
                    if (state.canDelete(roleId))
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: margin),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TTButton(
                            label: l10n.pplDeleteRole,
                            icon: AppIcons.delete,
                            variant: TTButtonVariant.destructive,
                            loading: state.checkingUsage,
                            onPressed: state.saving
                                ? null
                                : () => unawaited(
                                    confirmDeleteRole(
                                      context,
                                      ref,
                                      workspaceId: workspaceId,
                                      roleId: roleId,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
