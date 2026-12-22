import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/domain/services/search_folding.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_role_provider.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';

/// The user's workspaces with the selected one marked, then "Create a
/// workspace". The content of the switcher's sheet and popover; it closes them
/// by itself.
class WorkspaceList extends ConsumerStatefulWidget {
  const WorkspaceList({super.key, this.margin});

  /// More workspaces than this get a search field.
  static const int searchThreshold = 7;

  /// Start and end padding; the page margin when null.
  final double? margin;

  @override
  ConsumerState<WorkspaceList> createState() => _WorkspaceListState();
}

class _WorkspaceListState extends ConsumerState<WorkspaceList> {
  String _query = '';

  void _select(WorkspaceModel workspace, {required bool isSelected}) {
    if (!isSelected) {
      unawaited(
        ref.read(selectedWorkspaceIdProvider.notifier).select(workspace.id),
      );
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          context.l10n.wspSwitchedTo(workspace.name),
          Directionality.of(context),
        ),
      );
    }
    Navigator.pop(context);
  }

  void _create() {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    unawaited(router.push<void>(AppRoutes.workspaceNew));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all = ref.watch(workspacesProvider);
    final workspaces = all.value;
    if (workspaces == null) {
      // A retry in the background is still a failure to the user.
      final failed = all.hasError && (!all.isLoading || all.retrying);
      return failed
          ? SingleChildScrollView(
              child: TTErrorState(
                message: l10n.shellWorkspacesError,
                onRetry: () => retryWorkspaces(ref),
                fill: false,
              ),
            )
          : TTSkeletonList(rows: 3, margin: widget.margin);
    }

    final margin = widget.margin ?? AppBreakpoints.margin(context);
    final selectedId = ref.watch(
      selectedWorkspaceProvider.select((workspace) => workspace?.id),
    );
    final searchable = workspaces.length > WorkspaceList.searchThreshold;
    final shown = searchable
        ? [
            for (final workspace in workspaces)
              if (matchesSearch(workspace.name, _query)) workspace,
          ]
        : workspaces;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (searchable)
          Padding(
            padding: EdgeInsets.fromLTRB(margin, 0, margin, AppSpace.x2),
            child: TTTextField(
              label: l10n.workspaceSearchHint,
              showLabel: false,
              hint: l10n.workspaceSearchHint,
              prefix: const Icon(AppIcons.search),
              textInputAction: TextInputAction.search,
              onChanged: (query) => setState(() => _query = query),
            ),
          ),
        if (shown.isEmpty && workspaces.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: margin,
                vertical: AppSpace.x4,
              ),
              child: Text(
                l10n.workspaceNoMatches,
                style: context.type.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            primary: false,
            padding: EdgeInsets.zero,
            itemCount: shown.length + 1,
            itemBuilder: (context, i) {
              if (i == shown.length) {
                return TTListRow(
                  margin: margin,
                  leading: const SizedBox.square(
                    dimension: _WorkspaceRow.plateSize,
                    child: Icon(AppIcons.add, size: AppIconSizes.md),
                  ),
                  title: Text(l10n.wspCreateRow),
                  showDivider: false,
                  onTap: _create,
                );
              }
              final workspace = shown[i];
              final isSelected = workspace.id == selectedId;
              return _WorkspaceRow(
                key: ValueKey(workspace.id),
                workspace: workspace,
                isSelected: isSelected,
                margin: margin,
                onTap: () => _select(workspace, isSelected: isSelected),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WorkspaceRow extends ConsumerWidget {
  const _WorkspaceRow({
    super.key,
    required this.workspace,
    required this.isSelected,
    required this.margin,
    required this.onTap,
  });

  /// The side of a [WorkspacePlate], for the icon of the last row.
  static const double plateSize = 32;

  final WorkspaceModel workspace;
  final bool isSelected;
  final double margin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(workspaceRoleProvider(workspace));
    // Empty rather than missing until it is known, so that the row keeps its
    // height.
    final roleTitle = role == null ? '' : role.title ?? context.l10n.wspNoRole;
    return TTListRow(
      margin: margin,
      leading: WorkspacePlate(
        name: workspace.name,
        color: ColorUtils.parseHexColor(workspace.color),
        logoUrl: workspace.logoUrl,
      ),
      title: NameText(workspace.name),
      subtitle: NameText(roleTitle, maxLines: 1),
      semanticLabel: [
        workspace.name,
        roleTitle,
      ].where((s) => s.isNotEmpty).join(context.l10n.shellSemanticSeparator),
      selected: isSelected,
      trailing: isSelected
          ? const Icon(AppIcons.check, size: AppIconSizes.md)
          : null,
      onTap: onTap,
    );
  }
}
