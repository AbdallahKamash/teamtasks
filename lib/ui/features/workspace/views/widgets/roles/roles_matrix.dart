import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tag.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

/// Every permission by every role, for wide windows. A sliver: the role names
/// stay at the top, and the permission names at the start edge, while the rest
/// scrolls under them.
class RolesMatrix extends ConsumerStatefulWidget {
  const RolesMatrix({
    super.key,
    required this.workspaceId,
    required this.width,
    required this.onOpenRole,
  });

  final String workspaceId;

  /// The width to fill.
  final double width;
  final ValueChanged<String> onOpenRole;

  @override
  ConsumerState<RolesMatrix> createState() => _RolesMatrixState();
}

class _RolesMatrixState extends ConsumerState<RolesMatrix> {
  static const double _minLabelWidth = 260;
  static const double _minColumnWidth = 120;
  static const double _maxColumnWidth = 176;
  static const double _maxGrowth = 1.6;

  final _header = ScrollController();
  final _body = ScrollController();

  @override
  void initState() {
    super.initState();
    _header.addListener(() => _follow(_header, _body));
    _body.addListener(() => _follow(_body, _header));
  }

  @override
  void dispose() {
    _header.dispose();
    _body.dispose();
    super.dispose();
  }

  /// The names and the table scroll sideways as one.
  void _follow(ScrollController from, ScrollController to) {
    if (!to.hasClients || !to.position.hasContentDimensions) return;
    final offset = from.offset.clamp(0.0, to.position.maxScrollExtent);
    if (to.offset != offset) to.jumpTo(offset);
  }

  /// Brings a role that was just added, always the last column, into view.
  void _showLast() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _body.hasClients) {
      _body.jumpTo(_body.position.maxScrollExtent);
    }
  });

  /// Brings the focused column out from under the permission names, where
  /// moving the focus alone would leave it.
  void _reveal(int index, _MatrixLayout layout) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_body.hasClients) return;
        final start = index * layout.column;
        final room = math.max(layout.column, widget.width - layout.label);
        final offset = _body.offset.clamp(start + layout.column - room, start);
        if (offset != _body.offset) {
          _body.jumpTo(offset.clamp(0.0, _body.position.maxScrollExtent));
        }
      });

  @override
  Widget build(BuildContext context) {
    final provider = rolesEditorViewModelProvider(widget.workspaceId);
    final state = ref.watch(provider.select(RolesOutline.new)).state;
    ref.listen(provider.select((s) => s.edits.added.length), (before, after) {
      if (after > (before ?? 0)) _showLast();
    });
    final roles = rolesTopDown(state.setup);
    final growth = math.min(
      _maxGrowth,
      MediaQuery.textScalerOf(context).scale(10) / 10,
    );
    final minLabel = _minLabelWidth * growth;
    final column = ((widget.width - minLabel) / math.max(1, roles.length))
        .clamp(_minColumnWidth * growth, _maxColumnWidth * growth);
    final label = math.max(minLabel, widget.width - column * roles.length);
    final layout = (
      label: label,
      column: column,
      total: label + column * roles.length,
    );

    return SliverMainAxisGroup(
      slivers: [
        PinnedHeaderSliver(
          child: ColoredBox(
            color: context.colors.canvas,
            child: SingleChildScrollView(
              controller: _header,
              scrollDirection: Axis.horizontal,
              child: _MatrixRow(
                layout: layout,
                scroll: _header,
                strong: true,
                label: Text(context.l10n.pplPermissions),
                cells: [
                  for (final id in roles)
                    _RoleHeader(
                      state: state,
                      roleId: id,
                      onOpen: state.canEdit(id) || state.canDelete(id)
                          ? () => widget.onOpenRole(id)
                          : null,
                    ),
                ],
                cellsSetHeight: true,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Scrollbar(
            controller: _body,
            thumbVisibility: layout.total > widget.width,
            child: SingleChildScrollView(
              controller: _body,
              scrollDirection: Axis.horizontal,
              child: Column(
                children: [
                  for (final group in PermissionGroup.values) ...[
                    _MatrixRow(
                      layout: layout,
                      scroll: _body,
                      label: Padding(
                        padding: const EdgeInsets.only(top: AppSpace.x4),
                        child: Semantics(
                          header: true,
                          child: Text(
                            groupTitle(context.l10n, group),
                            style: context.type.label,
                          ),
                        ),
                      ),
                    ),
                    for (final key in group.keys)
                      _MatrixRow(
                        layout: layout,
                        scroll: _body,
                        label: _PermissionLabel(permission: key),
                        cells: [
                          for (final (i, id) in roles.indexed)
                            _Cell(
                              workspaceId: widget.workspaceId,
                              roleId: id,
                              permission: key,
                              width: layout.column,
                              onFocused: () => _reveal(i, layout),
                            ),
                        ],
                      ),
                  ],
                  const SizedBox(height: AppSpace.x4),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

typedef _MatrixLayout = ({double label, double column, double total});

/// A label and one cell per role, closed by a hairline.
///
/// The label lies over the cells and moves against the scrolling, so it stays
/// where it is. Both being in one row is what keeps them equally tall.
class _MatrixRow extends StatelessWidget {
  const _MatrixRow({
    required this.layout,
    required this.scroll,
    required this.label,
    this.cells = const [],
    this.strong = false,
    this.cellsSetHeight = false,
  });

  final _MatrixLayout layout;
  final ScrollController scroll;
  final Widget label;
  final List<Widget> cells;

  /// Draws the stronger line, under the role names.
  final bool strong;

  /// Whether the cells rather than the label decide how tall the row is.
  final bool cellsSetHeight;

  static const double _minHeight = 56;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final row = Row(
      crossAxisAlignment: cellsSetHeight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.stretch,
      children: [
        for (final cell in cells) SizedBox(width: layout.column, child: cell),
      ],
    );
    final pinned = AnimatedBuilder(
      animation: scroll,
      builder: (context, child) {
        final offset = scroll.hasClients ? math.max(0.0, scroll.offset) : 0.0;
        return Transform.translate(
          offset: Offset(context.isRtl ? -offset : offset, 0),
          child: child,
        );
      },
      child: Container(
        width: layout.label,
        color: colors.canvas,
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsetsDirectional.only(
          top: AppSpace.x2,
          bottom: AppSpace.x2,
          end: AppSpace.x4,
        ),
        child: DefaultTextStyle.merge(style: context.type.label, child: label),
      ),
    );
    return Container(
      width: layout.total,
      constraints: const BoxConstraints(minHeight: _minHeight),
      foregroundDecoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: strong ? colors.lineStrong : colors.line),
        ),
      ),
      child: Stack(
        children: cellsSetHeight
            ? [
                Padding(
                  padding: EdgeInsetsDirectional.only(start: layout.label),
                  child: row,
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  child: pinned,
                ),
              ]
            : [
                PositionedDirectional(
                  start: layout.label,
                  top: 0,
                  bottom: 0,
                  child: row,
                ),
                pinned,
              ],
      ),
    );
  }
}

class _RoleHeader extends StatelessWidget {
  const _RoleHeader({
    required this.state,
    required this.roleId,
    required this.onOpen,
  });

  final RolesEditorState state;
  final String roleId;

  /// Null when nothing about the role can change.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.x2,
        vertical: AppSpace.x3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (roleId == state.myRoleId)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.x1),
              child: TTTag(label: l10n.pplYourRole),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  roleName(l10n, state, roleId),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: type.bodyStrong,
                ),
              ),
              if (onOpen != null) ...[
                const SizedBox(width: AppSpace.x1),
                Icon(
                  AppIcons.edit,
                  size: AppIconSizes.sm,
                  color: context.colors.textSecondary,
                ),
              ],
            ],
          ),
          Text(
            l10n.pplPeople(state.memberCount(roleId)),
            textAlign: TextAlign.center,
            style: type.caption,
          ),
        ],
      ),
    );
    return MergeSemantics(
      child: Semantics(
        header: true,
        button: onOpen == null ? null : true,
        child: onOpen == null
            ? content
            : TTTappable(
                onTap: onOpen,
                borderRadius: AppShape.controlRadius,
                child: content,
              ),
      ),
    );
  }
}

class _PermissionLabel extends StatelessWidget {
  const _PermissionLabel({required this.permission});

  final String permission;

  @override
  Widget build(BuildContext context) {
    final (:title, :description) = permissionText(context.l10n, permission);
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.type.body),
          Text(description, style: context.type.label),
        ],
      ),
    );
  }
}

/// A checkbox where the user may edit the role; a mark where they may not.
/// Rebuilt only when it changes itself.
class _Cell extends ConsumerWidget {
  const _Cell({
    required this.workspaceId,
    required this.roleId,
    required this.permission,
    required this.width,
    required this.onFocused,
  });

  final String workspaceId;
  final String roleId;
  final String permission;
  final double width;
  final VoidCallback onFocused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final provider = rolesEditorViewModelProvider(workspaceId);
    final (allowed, lock, saving, name) = ref.watch(
      provider.select(
        (s) => (
          s.isAllowed(roleId, permission),
          s.lockOf(roleId, permission),
          s.saving,
          roleName(l10n, s, roleId),
        ),
      ),
    );
    final role = isolate(name);
    final title = permissionText(l10n, permission).title;
    final label = allowed
        ? l10n.pplCellOn(role, title)
        : l10n.pplCellOff(role, title);

    if (lock == PermissionLock.readOnly) {
      return Semantics(
        container: true,
        label: label,
        child: Icon(
          allowed ? AppIcons.check : AppIcons.close,
          size: AppIconSizes.md,
          color: allowed ? colors.textPrimary : colors.lineStrong,
        ),
      );
    }
    final reason = lock == null ? null : lockReason(l10n, lock);
    final box = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) {
        if (focused) onFocused();
      },
      child: MergeSemantics(
        child: Semantics(
          label: reason == null ? label : l10n.polCCellLocked(label, reason),
          child: TTCheckbox(
            label: '',
            value: allowed,
            // Centres the box: the whole cell is the target.
            padding: EdgeInsetsDirectional.only(
              start: (width - AppIconSizes.md) / 2,
            ),
            onChanged: lock != null || saving
                ? null
                : (value) => ref
                      .read(provider.notifier)
                      .setPermission(roleId, permission, value: value),
          ),
        ),
      ),
    );
    return reason == null
        ? box
        : Tooltip(
            message: reason,
            excludeFromSemantics: true,
            triggerMode: TooltipTriggerMode.tap,
            child: Stack(
              alignment: Alignment.center,
              children: [
                box,
                // An empty box looks the same locked and open.
                PositionedDirectional(
                  start: (width + AppIconSizes.md) / 2 + AppSpace.x1,
                  child: Icon(
                    AppIcons.lock,
                    size: AppIconSizes.sm,
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          );
  }
}
