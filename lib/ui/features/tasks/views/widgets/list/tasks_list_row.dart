import 'dart:async';

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_permissions.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_swipe_action.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_access.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/due_now.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';

enum TaskRowAction { open, submit, edit, delete }

/// A [TaskRow] with its actions: a menu, and on a phone a swipe to submit.
class TasksListRow extends ConsumerWidget {
  const TasksListRow({
    super.key,
    required this.task,
    required this.tab,
    required this.workspace,
    required this.onAction,
    this.selected = false,
  });

  static const double _avatarSize = 24;

  final TaskModel task;
  final TasksTab tab;

  /// Null while it loads; the task can only be opened then.
  final WorkspaceContext? workspace;
  final ValueChanged<TaskRowAction> onAction;
  final bool selected;

  List<TTMenuItem<TaskRowAction>> _items(
    AppLocalizations l10n,
    TaskPermissions may,
  ) => [
    TTMenuItem(
      value: TaskRowAction.open,
      label: l10n.tslOpen,
      icon: AppIcons.tasks,
    ),
    if (may.canSubmit)
      TTMenuItem(
        value: TaskRowAction.submit,
        label: workspace!.completesDirectly
            ? l10n.taskDetailCompleteTask
            : l10n.tslSubmitReview,
        icon: workspace!.completesDirectly ? AppIcons.check : AppIcons.send,
      ),
    if (may.canEdit)
      TTMenuItem(
        value: TaskRowAction.edit,
        label: l10n.permActionEdit,
        icon: AppIcons.edit,
      ),
    if (may.canDelete)
      TTMenuItem(
        value: TaskRowAction.delete,
        label: l10n.deleteLabel,
        icon: AppIcons.delete,
        destructive: true,
      ),
  ];

  Future<void> _openMenu(
    BuildContext context,
    List<TTMenuItem<TaskRowAction>> items,
  ) async {
    unawaited(AppHaptics.selection());
    final action = await showTTMenu<TaskRowAction>(
      context,
      items: items,
      title: task.title,
    );
    if (action != null) onAction(action);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = watchDueNow(ref, task);
    final l10n = context.l10n;
    final compact = context.windowClass == WindowClass.compact;
    final may = workspace?.accessTo(task) ?? TaskPermissions.none;
    final items = _items(l10n, may);
    // A finished task belongs to whoever did it, not to who approved it.
    final assignee = tab == TasksTab.mine
        ? null
        : workspace?.memberById(
            tab == TasksTab.done
                ? task.workerId ?? task.assigneeId
                : task.assigneeId,
          );
    final name = assignee?.displayName.trim() ?? '';

    final row = Builder(
      // Its context anchors the popup to the row.
      builder: (context) => TaskRow(
        task: task,
        now: now,
        selected: selected,
        showAssignee: assignee != null,
        assigneeName: name,
        assigneeImageUrl: assignee?.pfp,
        onTap: () => onAction(TaskRowAction.open),
        onLongPress: () => unawaited(_openMenu(context, items)),
        trailing: compact
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (name.isNotEmpty)
                    ExcludeSemantics(
                      child: TTAvatar(
                        name: name,
                        imageUrl: assignee?.pfp,
                        size: _avatarSize,
                      ),
                    ),
                  TTMenuButton<TaskRowAction>(
                    label: l10n.tslActionsFor(task.title),
                    items: items,
                    onSelected: onAction,
                  ),
                ],
              ),
      ),
    );
    // Wide rows have a button for the menu.
    if (!compact) return row;
    final swipes = may.canSubmit;
    // What a long press offers, for those who cannot see that it does. The
    // swipe brings its own action.
    final actions = {
      for (final item in items)
        if (item.value != TaskRowAction.open &&
            !(swipes && item.value == TaskRowAction.submit))
          CustomSemanticsAction(label: item.label): () => onAction(item.value),
    };
    final described = MergeSemantics(
      child: Semantics(
        customSemanticsActions: actions.isEmpty ? null : actions,
        child: row,
      ),
    );
    if (!swipes) return described;
    return TTSwipeAction(
      label: workspace!.completesDirectly
          ? l10n.tslSwipeComplete
          : l10n.tslSwipeSubmit,
      icon: workspace!.completesDirectly ? AppIcons.check : AppIcons.send,
      onTriggered: () => onAction(TaskRowAction.submit),
      child: described,
    );
  }
}
