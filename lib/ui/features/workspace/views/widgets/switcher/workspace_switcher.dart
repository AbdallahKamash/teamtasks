import 'dart:async';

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
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_list.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_popover.dart';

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
      leading: _Fade(id: workspace.id, child: _plate(workspace)),
      title: _Fade(
        id: workspace.id,
        child: Text(
          workspace.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      trailing: Icon(
        AppIcons.chevronDown,
        size: AppIconSizes.md,
        color: context.colors.textSecondary,
      ),
      semanticLabel: context.l10n.wspSwitchSemantics(workspace.name),
      onTap: () => unawaited(showWorkspaceSwitcher(context)),
    );
  }

  Widget _compact(BuildContext context, WorkspaceModel workspace) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: margin ?? AppBreakpoints.margin(context),
        ),
        // The popover lines up with the button, not with the page.
        child: Builder(
          builder: (context) => Semantics(
            container: true,
            button: true,
            label: context.l10n.wspSwitchSemantics(workspace.name),
            child: TTTappable(
              borderRadius: AppShape.controlRadius,
              onTap: () => unawaited(showWorkspaceSwitcher(context)),
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _compactHeight),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpace.x2,
                    children: [
                      _Fade(
                        id: workspace.id,
                        child: _plate(workspace, size: _compactPlate),
                      ),
                      Flexible(
                        child: _Fade(
                          id: workspace.id,
                          child: Text(
                            workspace.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.label,
                          ),
                        ),
                      ),
                      Icon(
                        AppIcons.chevronDown,
                        size: AppIconSizes.sm,
                        color: context.colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _plate(WorkspaceModel workspace, {double size = 32}) =>
      ExcludeSemantics(
        child: WorkspacePlate(
          name: workspace.name,
          color: ColorUtils.parseHexColor(workspace.color),
          logoUrl: workspace.logoUrl,
          size: size,
        ),
      );
}

/// The large form, for the page of the workspace itself: [child] says which one
/// it is, and touching it opens [showWorkspaceSwitcher].
class WorkspaceSwitcherHeading extends StatelessWidget {
  const WorkspaceSwitcherHeading({
    super.key,
    required this.workspace,
    required this.plateSize,
    this.enabled = true,
  });

  final WorkspaceModel workspace;
  final double plateSize;

  /// When false it only says which workspace this is.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: plateSize),
      child: Row(
        children: [
          _Fade(
            id: workspace.id,
            child: WorkspaceSwitcherButton._plate(workspace, size: plateSize),
          ),
          const SizedBox(width: AppSpace.x4),
          Flexible(
            child: _Fade(
              id: workspace.id,
              child: Text(workspace.name, style: context.type.title),
            ),
          ),
          if (enabled) ...[
            const SizedBox(width: AppSpace.x2),
            Icon(
              AppIcons.chevronDown,
              size: AppIconSizes.md,
              color: context.colors.textSecondary,
            ),
          ],
        ],
      ),
    );
    if (!enabled) return Semantics(header: true, child: content);
    return Semantics(
      container: true,
      header: true,
      button: true,
      label: context.l10n.wspSwitchSemantics(workspace.name),
      child: TTTappable(
        borderRadius: AppShape.controlRadius,
        onTap: () => unawaited(showWorkspaceSwitcher(context)),
        child: ExcludeSemantics(child: content),
      ),
    );
  }
}

/// Fades from one workspace to the next, in place.
class _Fade extends StatelessWidget {
  const _Fade({required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppMotion.resolve(context, AppMotion.base),
    switchInCurve: AppMotion.enter,
    switchOutCurve: AppMotion.exit,
    layoutBuilder: (current, previous) => Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        for (final child in previous) ExcludeSemantics(child: child),
        ?current,
      ],
    ),
    child: KeyedSubtree(key: ValueKey(id), child: child),
  );
}

/// Lists the user's workspaces, selects the one they pick and offers to create
/// another.
///
/// A sheet on compact widths. On wider ones a popover under the widget that
/// [context] belongs to, so pass the context of the button that opened it.
Future<void> showWorkspaceSwitcher(BuildContext context) {
  final title = context.l10n.workspacesSheetTitle;
  if (context.windowClass == WindowClass.compact) {
    return showTTSheet<void>(
      context,
      title: title,
      padded: false,
      scrollable: false,
      builder: (_) => const WorkspaceList(),
    );
  }
  return showWorkspacePopover(
    context,
    title: title,
    child: const WorkspaceList(margin: AppSpace.x4),
  );
}
