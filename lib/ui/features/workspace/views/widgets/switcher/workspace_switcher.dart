// STUB — replaced in Phase 18.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';

/// The selected workspace; opens [showWorkspaceSwitcher]. Shows nothing while
/// there is none.
///
/// A full row for the sidebar, or with [compact] a small one as wide as the
/// name, for under the title of a page. The shell uses both.
class WorkspaceSwitcherButton extends ConsumerWidget {
  const WorkspaceSwitcherButton({super.key, this.margin, this.compact = false});

  static const double _compactHeight = 48;
  static const double _compactPlate = 28;

  final bool compact;

  /// Start and end padding; the page margin when null.
  final double? margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(selectedWorkspaceProvider);
    if (workspace == null) return const SizedBox.shrink();
    if (compact) return _compact(context, workspace);
    return TTListRow(
      margin: margin,
      showDivider: false,
      leading: _plate(workspace),
      title: Text(workspace.name),
      trailing: const Icon(AppIcons.chevronDown, size: AppIconSizes.md),
      semanticLabel: context.l10n.workspaceSwitchSemantics(workspace.name),
      onTap: () => showWorkspaceSwitcher(context),
    );
  }

  Widget _compact(BuildContext context, WorkspaceModel workspace) {
    final colors = context.colors;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: margin ?? AppBreakpoints.margin(context),
        ),
        child: Semantics(
          container: true,
          button: true,
          label: context.l10n.workspaceSwitchSemantics(workspace.name),
          child: TTTappable(
            borderRadius: AppShape.controlRadius,
            onTap: () => showWorkspaceSwitcher(context),
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _compactHeight),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpace.x2,
                  children: [
                    _plate(workspace, size: _compactPlate),
                    Flexible(
                      child: Text(
                        workspace.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.label,
                      ),
                    ),
                    Icon(
                      AppIcons.chevronDown,
                      size: AppIconSizes.sm,
                      color: colors.textSecondary,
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
}

/// Lists the user's workspaces and selects the one they pick.
Future<void> showWorkspaceSwitcher(BuildContext context) => showTTSheet<void>(
  context,
  title: context.l10n.workspacesSheetTitle,
  padded: false,
  builder: (context) => const _WorkspaceList(),
);

class _WorkspaceList extends ConsumerWidget {
  const _WorkspaceList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaces = ref.watch(workspacesProvider).value ?? const [];
    final selected = ref.watch(selectedWorkspaceProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final workspace in workspaces)
          TTListRow(
            leading: _plate(workspace),
            title: Text(workspace.name),
            selected: workspace.id == selected?.id,
            trailing: workspace.id == selected?.id
                ? const Icon(AppIcons.check, size: AppIconSizes.md)
                : null,
            onTap: () async {
              final navigator = Navigator.of(context);
              await ref
                  .read(selectedWorkspaceIdProvider.notifier)
                  .select(workspace.id);
              navigator.pop();
            },
          ),
      ],
    );
  }
}

Widget _plate(WorkspaceModel workspace, {double size = 32}) => ExcludeSemantics(
  child: WorkspacePlate(
    name: workspace.name,
    color: ColorUtils.parseHexColor(workspace.color),
    logoUrl: workspace.logoUrl,
    size: size,
  ),
);
