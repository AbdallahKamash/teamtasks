import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/due_date.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/due_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/written_text.dart';

/// One task in a list: status, title, then priority, due date and checklist
/// progress, with the assignee at the end.
///
/// A row shows at most one thing in signal: an overdue date before a rejected
/// status before a very urgent priority. The others keep their shape in ink. A
/// completed task shows none.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.now,
    this.onTap,
    this.onLongPress,
    this.assigneeName,
    this.assigneeImageUrl,
    this.showAssignee = true,
    this.selected = false,
    this.trailing,
  });

  static const double _avatarSize = 24;

  final TaskModel task;

  /// The moment due dates are described from.
  final DateTime now;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Null or empty when the assignee is unknown or there is none.
  final String? assigneeName;
  final String? assigneeImageUrl;
  final bool showAssignee;
  final bool selected;

  /// Replaces the assignee's avatar, for example with a menu button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = task.taskStatus;
    final completed = status.isCompleted;
    final overdue = task.isOverdue(now);
    final rejected = status == TaskStatus.rejected;

    final meta = [
      if (task.priority != TaskPriority.normal)
        _inInk(
          context,
          when: overdue || rejected,
          child: PriorityMark(priority: task.priority, muted: completed),
        ),
      if (task.dueAt != null)
        DueChip(dueAt: task.dueAt, now: now, completed: completed),
      if (task.checklistTotal > 0) _Progress(task: task),
    ];
    final name = assigneeName?.trim() ?? '';

    return TTListRow(
      onTap: onTap,
      onLongPress: onLongPress,
      selected: selected,
      semanticLabel: _semanticLabel(context.l10n, name),
      leading: _inInk(
        context,
        when: overdue,
        child: StatusGlyph(status: status),
      ),
      title: WrittenText(
        task.title,
        style: completed
            ? TextStyle(
                color: colors.textSecondary,
                decoration: TextDecoration.lineThrough,
                decorationColor: colors.textSecondary,
              )
            : null,
      ),
      subtitle: meta.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: AppSpace.x1),
              child: Wrap(
                spacing: AppSpace.x3,
                runSpacing: AppSpace.x1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: meta,
              ),
            ),
      trailing:
          trailing ??
          (showAssignee && name.isNotEmpty
              ? ExcludeSemantics(
                  child: TTAvatar(
                    name: name,
                    imageUrl: assigneeImageUrl,
                    size: _avatarSize,
                  ),
                )
              : null),
    );
  }

  String _semanticLabel(AppLocalizations l10n, String assignee) => [
    task.title,
    task.taskStatus.localizedLabel(l10n),
    if (task.priority != TaskPriority.normal)
      l10n.shellTaskPriority(task.priority.localizedLabel(l10n)),
    ?_spokenDue(l10n),
    if (task.checklistTotal > 0)
      l10n.shellTaskChecklist(task.checklistDone, task.checklistTotal),
    if (showAssignee && assignee.isNotEmpty) l10n.shellTaskAssignee(assignee),
  ].join(l10n.shellSemanticSeparator);

  /// What [DueChip] says to screen readers, with the date written out.
  String? _spokenDue(AppLocalizations l10n) {
    final due = DueDescriptor.of(
      task.dueAt,
      now,
      completed: task.taskStatus.isCompleted,
    );
    String date(DateFormat format) =>
        (format..useNativeDigits = false).format(task.dueAt!.toLocal());
    return switch (due) {
      null => null,
      Overdue(days: 0) => l10n.dsDataOverdueToday,
      Overdue(:final days) => l10n.dsDataOverdueDaysSpoken(days),
      DueToday() => l10n.dsDataDueSpoken(l10n.dsDataDueToday),
      DueTomorrow() => l10n.dsDataDueSpoken(l10n.dsDataDueTomorrow),
      DueOnWeekday() => l10n.dsDataDueSpoken(
        date(DateFormat('EEEE d', l10n.localeName)),
      ),
      DueOnDate(date: final day) => l10n.dsDataDueSpoken(
        date(
          day.year == now.toLocal().year
              ? DateFormat.MMMMd(l10n.localeName)
              : DateFormat.yMMMMd(l10n.localeName),
        ),
      ),
    };
  }
}

/// Draws the signal colour of [child] in ink, for a row that already has its
/// one signal element.
Widget _inInk(
  BuildContext context, {
  required bool when,
  required Widget child,
}) {
  // Always present, so that a glyph keeps its state when [when] changes.
  final theme = Theme.of(context);
  final colors = context.colors;
  return Theme(
    data: when
        ? theme.copyWith(
            extensions: [
              ...theme.extensions.values,
              colors.copyWith(
                signal: colors.textPrimary,
                signalText: colors.textPrimary,
              ),
            ],
          )
        : theme,
    child: child,
  );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.x1,
      children: [
        Icon(
          AppIcons.checklist,
          size: AppIconSizes.sm,
          color: colors.textSecondary,
          applyTextScaling: true,
        ),
        Text(
          '${task.checklistDone}/${task.checklistTotal}',
          // Right-to-left text would swap the two numbers.
          textDirection: TextDirection.ltr,
          style: context.type.label.tabular,
        ),
      ],
    );
  }
}
