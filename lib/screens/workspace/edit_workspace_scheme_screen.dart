import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/core/widgets/unsaved_changes_guard.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_scheme_view_model.dart';

class EditWorkspaceSchemeScreen extends ConsumerStatefulWidget {
  const EditWorkspaceSchemeScreen({super.key, required this.workspace});

  final WorkspaceModel workspace;

  @override
  ConsumerState<EditWorkspaceSchemeScreen> createState() =>
      _EditWorkspaceSchemeScreenState();
}

class _EditWorkspaceSchemeScreenState
    extends ConsumerState<EditWorkspaceSchemeScreen> {
  final _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _handleAddRole() {
    final added = ref
        .read(workspaceSchemeViewModelProvider(widget.workspace).notifier)
        .addRole(_titleController.text);
    showFeedbackToast(added.feedback);
    if (added.ok) {
      _titleController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uiState = ref.watch(
      workspaceSchemeViewModelProvider(widget.workspace),
    );
    final vm = ref.read(
      workspaceSchemeViewModelProvider(widget.workspace).notifier,
    );
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final roleEntries = uiState.roles.entries.toList();

    return UnsavedChangesGuard(
      hasUnsavedChanges: uiState.dirty,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.schemeScreenTitle),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.schemeAddRoleLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _titleController,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _handleAddRole(),
                            decoration: InputDecoration(
                              hintText: l10n.schemeAddRoleHint,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: IconButton.filledTonal(
                            onPressed: uiState.isBusy ? null : _handleAddRole,
                            icon: const Icon(Icons.add_rounded),
                            tooltip: l10n.addLabel,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.schemeRolesSection,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Expanded(
                      child: _buildBody(
                        context,
                        uiState: uiState,
                        vm: vm,
                        roleEntries: roleEntries,
                        scheme: scheme,
                        semantic: semantic,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppPrimaryButton(
                      label: l10n.saveChanges,
                      isLoading: uiState.isSaving,
                      onPressed:
                          uiState.isLoadingPermissions ||
                              uiState.loadError != null ||
                              uiState.isBusy
                          ? null
                          : () async {
                              final result = await vm.save();
                              showFeedbackToast(result.feedback);
                              if (result.ok && context.mounted) {
                                ref.read(routerProvider).pop();
                              }
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required WorkspaceSchemeUiState uiState,
    required WorkspaceSchemeViewModel vm,
    required List<MapEntry<String, String>> roleEntries,
    required ColorScheme scheme,
    required AppSemanticColors semantic,
  }) {
    final l10n = context.l10n;
    if (uiState.isLoadingPermissions) {
      return const FormDetailSkeleton();
    }

    if (uiState.loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: semantic.danger,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(uiState.loadError!, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () {
                  unawaited(AppHaptics.light());
                  unawaited(vm.loadPermissions());
                },
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(l10n.retryLabel),
              ),
            ],
          ),
        ),
      );
    }

    if (roleEntries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree_outlined,
              size: 48,
              color: semantic.textMuted,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.schemeEmptyRoles,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: semantic.textMuted),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator.adaptive(
      onRefresh: () {
        unawaited(AppHaptics.light());
        return vm.loadPermissions();
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: roleEntries.length,
        padding: EdgeInsets.only(
          bottom: AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
        ),
        itemBuilder: (context, index) {
          final entry = roleEntries[index];
          final roleId = entry.key;
          final roleName = entry.value;
          final possibleManagers = roleEntries
              .where((e) => e.key != roleId)
              .toList();
          final rawManagerId = uiState.scheme[roleId];
          final safeManagerId =
              possibleManagers.any((e) => e.key == rawManagerId)
              ? rawManagerId
              : null;
          final isExpanded = uiState.expandedRoles.contains(roleId);
          final rolePerms = vm.permissionsFor(roleId);
          final isFullAdmin = WorkspaceSchemeViewModel.hasAllPermissions(
            rolePerms,
          );

          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  onTap: () => vm.toggleExpanded(roleId),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            roleName,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isFullAdmin)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: AppSpacing.xs,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.pill,
                                ),
                              ),
                              child: Text(
                                l10n.schemeAdminBadge,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ),
                        IconButton(
                          tooltip: l10n.schemeDeleteRoleTooltip,
                          onPressed: uiState.isBusy
                              ? null
                              : () async => showFeedbackToast(
                                  (await vm.removeRole(roleId)).feedback,
                                ),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: semantic.danger,
                          ),
                        ),
                        Icon(
                          isExpanded
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          color: semantic.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isExpanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Divider(color: semantic.borderSubtle, height: 1),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String?>(
                          initialValue: safeManagerId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.schemeReportsToLabel,
                          ),
                          items: [
                            DropdownMenuItem<String?>(
                              child: Text(l10n.schemeNoManagerOption),
                            ),
                            ...possibleManagers.map(
                              (m) => DropdownMenuItem<String?>(
                                value: m.key,
                                child: Text(
                                  m.value,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: uiState.isBusy
                              ? null
                              : (val) => showFeedbackToast(
                                  vm.setManager(roleId, val).feedback,
                                ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.schemeSelectAllAdmin),
                          subtitle: Text(l10n.schemeSelectAllAdminSubtitle),
                          value: isFullAdmin,
                          onChanged: uiState.isBusy
                              ? null
                              : (val) => showFeedbackToast(
                                  vm
                                      .toggleAllAdminPermissions(roleId, val)
                                      .feedback,
                                ),
                        ),
                        Divider(color: semantic.borderSubtle),
                        const SizedBox(height: AppSpacing.xs),
                        _PermissionSection(
                          title: l10n.permCategoryTasks,
                          perms: rolePerms,
                          items: [
                            ('tasks_add', l10n.permActionAdd),
                            ('tasks_edit', l10n.permActionEdit),
                            ('tasks_delete', l10n.permActionDelete),
                          ],
                          onChanged: (key, val) => showFeedbackToast(
                            vm.setPermission(roleId, key, val).feedback,
                          ),
                        ),
                        _PermissionSection(
                          title: l10n.permCategoryMessages,
                          perms: rolePerms,
                          items: [
                            ('messages_add', l10n.permActionAdd),
                            ('messages_edit', l10n.permActionEdit),
                            ('messages_delete', l10n.permActionDelete),
                          ],
                          onChanged: (key, val) => showFeedbackToast(
                            vm.setPermission(roleId, key, val).feedback,
                          ),
                        ),
                        _PermissionSection(
                          title: l10n.permCategoryWorkspace,
                          perms: rolePerms,
                          items: [
                            ('workspace_edit', l10n.permActionEdit),
                            ('workspace_delete', l10n.permActionDelete),
                          ],
                          onChanged: (key, val) => showFeedbackToast(
                            vm.setPermission(roleId, key, val).feedback,
                          ),
                        ),
                        _PermissionSection(
                          title: l10n.permCategoryRoles,
                          perms: rolePerms,
                          items: [
                            ('roles_add', l10n.permActionAdd),
                            ('roles_edit', l10n.permActionEdit),
                            ('roles_delete', l10n.permActionDelete),
                          ],
                          onChanged: (key, val) => showFeedbackToast(
                            vm.setPermission(roleId, key, val).feedback,
                          ),
                        ),
                        _PermissionSection(
                          title: l10n.permCategoryPeople,
                          perms: rolePerms,
                          items: [
                            ('people_add', l10n.permActionAdd),
                            ('people_edit', l10n.permActionEdit),
                            ('people_delete', l10n.permActionDelete),
                          ],
                          onChanged: (key, val) => showFeedbackToast(
                            vm.setPermission(roleId, key, val).feedback,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PermissionSection extends StatelessWidget {
  const _PermissionSection({
    required this.title,
    required this.perms,
    required this.items,
    required this.onChanged,
  });

  final String title;
  final Map<String, bool> perms;
  final List<(String, String)> items;
  final void Function(String key, bool value) onChanged;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: semantic.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: items.map((item) {
              final (key, label) = item;
              final checked = perms[key] == true;
              return InkWell(
                borderRadius: BorderRadius.circular(AppRadii.sm),
                onTap: () => onChanged(key, !checked),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: checked,
                        onChanged: (v) => onChanged(key, v == true),
                      ),
                      Flexible(child: Text(label)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
