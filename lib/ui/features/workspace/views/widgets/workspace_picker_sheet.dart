import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_switcher_view_model.dart';

/// Opens the workspace switcher sheet on compact screens (< 600dp) or an
/// elevated floating popover card on tablet/desktop screens (>= 600dp).
Future<void> showWorkspacePicker(BuildContext context) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final width = MediaQuery.sizeOf(context).width;
  if (width < 600) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.74,
        ),
        child: const WorkspacePickerSheet(isPopover: false),
      ),
    );
    return;
  }

  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.closeLabel,
    barrierColor: Colors.black.withValues(alpha: 0.25),
    transitionDuration: reduceMotion ? Duration.zero : AppDurations.fast,
    pageBuilder: (dialogCtx, _, _) {
      final semantic = Theme.of(dialogCtx).extension<AppSemanticColors>();
      return SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(
              top: kToolbarHeight + AppSpacing.sm,
              left: AppSpacing.md,
              right: AppSpacing.md,
            ),
            child: Material(
              color: Theme.of(dialogCtx).colorScheme.surface,
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.xl),
                side: BorderSide(
                  color:
                      semantic?.borderSubtle ??
                      Theme.of(dialogCtx).colorScheme.outline,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 440,
                  maxHeight: 520,
                ),
                child: const WorkspacePickerSheet(isPopover: true),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, animation, _, child) {
      if (reduceMotion) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          alignment: Alignment.topCenter,
          child: child,
        ),
      );
    },
  );
}

class WorkspacePickerSheet extends ConsumerStatefulWidget {
  const WorkspacePickerSheet({super.key, required this.isPopover});

  final bool isPopover;

  @override
  ConsumerState<WorkspacePickerSheet> createState() =>
      _WorkspacePickerSheetState();
}

class _WorkspacePickerSheetState extends ConsumerState<WorkspacePickerSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(workspaceSwitcherViewModelProvider);
    final vm = ref.read(workspaceSwitcherViewModelProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;

    final filtered = WorkspaceSwitcherState.filterList(
      state.workspaces,
      _query,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            widget.isPopover ? AppSpacing.md : 0,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(Icons.workspaces_rounded, size: 20, color: scheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.workspacesSheetTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  DisplayFormatters.formatCount(state.workspaces.length),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              if (widget.isPopover)
                IconButton(
                  tooltip: l10n.closeLabel,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
            ],
          ),
        ),
        if (state.workspaces.length >= 4)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xxs,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l10n.workspaceSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                isDense: true,
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: l10n.searchClearTooltip,
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
            ),
          ),
        Flexible(
          child: filtered.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xl,
                  ),
                  child: Text(
                    l10n.workspaceNoMatches,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: semantic.textMuted,
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final workspace = filtered[index];
                    final isSelected = workspace.id == state.selected?.id;
                    return _WorkspaceRowTile(
                      workspace: workspace,
                      isSelected: isSelected,
                      onTap: () async {
                        await vm.selectWorkspace(workspace.id);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    );
                  },
                ),
        ),
        Divider(color: semantic.borderSubtle, height: 1),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm + MediaQuery.viewPaddingOf(context).bottom * 0.25,
          ),
          child: AppPrimaryButton(
            label: l10n.navAddWorkspace,
            icon: Icons.add_rounded,
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.of(context).pop();
              unawaited(router.push(AppRoutes.addWorkspace));
            },
          ),
        ),
      ],
    );
  }
}

class _WorkspaceRowTile extends StatelessWidget {
  const _WorkspaceRowTile({
    required this.workspace,
    required this.isSelected,
    required this.onTap,
  });

  final WorkspaceModel workspace;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final wsColor = ColorUtils.parseHexColor(workspace.color);
    final roleCount = workspace.roles?.length ?? 0;
    final subtitle = (workspace.description?.trim().isNotEmpty ?? false)
        ? workspace.description!.trim()
        : l10n.workspaceRoleCount(roleCount);

    return Material(
      color: isSelected
          ? scheme.primaryContainer.withValues(alpha: 0.35)
          : semantic.surfaceSubtle.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(
          color: isSelected
              ? scheme.primary.withValues(alpha: 0.55)
              : semantic.borderSubtle,
          width: isSelected ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              AppAvatar(
                name: workspace.name,
                imageUrl: workspace.logoUrl,
                radius: 20,
                backgroundColor: wsColor,
                foregroundColor: Colors.white,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workspace.name.orPlaceholder(l10n.workspaceDefaultName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  Icons.check_circle_rounded,
                  color: scheme.primary,
                  size: 22,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
