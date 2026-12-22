import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/due_date.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/due_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_flow.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_header.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_text.dart';

/// The facts about a task, one per ruled line; two columns where there is
/// room. What the user may change opens a list of choices.
class DetailProperties extends ConsumerWidget {
  const DetailProperties({
    super.key,
    required this.task,
    required this.workspace,
    required this.flow,
    required this.now,
    required this.busy,
  });

  static const double _twoColumnsFrom = 560;

  final TaskModel task;
  final WorkspaceContext workspace;
  final TaskFlow flow;
  final DateTime now;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final permissions = workspace.permissionsFor(task);
    // During a review the assignee is the reviewer; that change needs the
    // rules of the edit form.
    final canReassign =
        permissions.canReassign ||
        (permissions.canEdit && task.taskStatus.canWorkerSubmit);
    final reviewer = flow.reviewerId;

    final rows = [
      _Property(
        label: l10n.tdtAssignee,
        spoken: _workerName(l10n),
        onTap: canReassign && !busy
            ? (context) => unawaited(_pickAssignee(context, ref))
            : null,
        value: _Person(
          name: _workerName(l10n),
          uid: flow.workerId,
          workspace: workspace,
        ),
      ),
      _Property(
        label: l10n.tdtReviewer,
        value: reviewer != null
            ? _Person(
                name: personName(l10n, workspace, reviewer),
                uid: reviewer,
                workspace: workspace,
              )
            : _Plain(
                flow.isReviewed
                    ? reviewerLabel(context, flow, workspace) ??
                          l10n.tdtUnassigned
                    : l10n.tdtNoReview,
                quiet: !flow.isReviewed || flow.reviewerRole == null,
              ),
      ),
      _Property(
        label: l10n.tdtDue,
        spoken: task.dueAt == null
            ? l10n.dsInputNoDate
            : formatDate(task.dueAt!, DateFormat.yMMMMEEEEd(l10n.localeName)),
        onTap: permissions.canEdit && !busy
            ? (context) => unawaited(_pickDueDate(context, ref))
            : null,
        value: _Due(task: task, now: now),
      ),
      _Property(
        label: l10n.tdtPriority,
        value: InInk(
          when: task.taskStatus.isCompleted,
          child: PriorityMark(priority: task.priority, showLabel: true),
        ),
      ),
      _Property(
        label: l10n.tdtCreatedBy,
        value: _Person(
          name: personName(
            l10n,
            workspace,
            task.creatorId,
            whenNone: l10n.tdtUnknownPerson,
          ),
          uid: task.creatorId,
          workspace: workspace,
        ),
      ),
      if (task.createdAt case final createdAt?)
        _Property(
          label: l10n.tdtCreatedOn,
          value: _Plain(
            formatDate(createdAt, DateFormat.yMMMd(l10n.localeName)),
          ),
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
        final columns = constraints.maxWidth >= _twoColumnsFrom * scale ? 2 : 1;
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.colors.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i += columns)
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: context.colors.line),
                    ),
                  ),
                  child: columns == 1
                      ? rows[i]
                      : Row(
                          spacing: AppSpace.x8,
                          children: [
                            Expanded(child: rows[i]),
                            Expanded(
                              child: i + 1 < rows.length
                                  ? rows[i + 1]
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _workerName(AppLocalizations l10n) => personName(
    l10n,
    workspace,
    flow.workerId,
    whenNone: task.taskStatus.canWorkerSubmit ? null : l10n.tdtUnknownPerson,
  );

  Future<void> _pickAssignee(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final roles = workspace.workspace.roles ?? const {};
    final options = workspace.assignees;
    final picked = await showTTPicker<String>(
      context: context,
      title: l10n.tdtAssignee,
      builder: (context, title) => TTPickerBody(
        title: title,
        itemCount: options.length,
        itemBuilder: (context, index) {
          final option = options[index];
          final name = personName(l10n, workspace, option.uid);
          return TTOptionRow(
            label: option.uid == workspace.uid
                ? l10n.taskAssigneeSelfSuffix(name)
                : name,
            subtitle: roles[option.roleId] ?? l10n.noRole,
            leading: TTAvatar(name: name, imageUrl: option.pfp),
            selected: option.uid == flow.workerId,
            onTap: () => Navigator.pop(context, option.uid),
          );
        },
      ),
    );
    if (picked == null || !context.mounted) return;
    // The same person again only makes sense to reopen a finished task.
    if (picked == flow.workerId && !task.taskStatus.isCompleted) return;
    await ref
        .read(taskDetailViewModelProvider(task.id).notifier)
        .reassignTask(task: task, newAssigneeId: picked);
  }

  Future<void> _pickDueDate(BuildContext context, WidgetRef ref) async {
    final picked = await _showDueDatePicker(
      context,
      value: task.dueAt?.toLocal(),
      now: now,
    );
    if (picked == null || !context.mounted) return;
    final day = picked.day;
    final current = task.dueAt;
    if (day == null ? current == null : _isSameDay(current, day)) return;
    await ref
        .read(taskDetailViewModelProvider(task.id).notifier)
        .setDueDate(
          task,
          // Its last second: at midnight it would be overdue all day.
          day == null
              ? null
              : DateTime(day.year, day.month, day.day, 23, 59, 59),
        );
  }
}

bool _isSameDay(DateTime? a, DateTime b) =>
    a != null && calendarDaysBetween(a, b) == 0;

/// The choices of `TTDateField`, opened from a line of the document instead of
/// a form field. Null when dismissed.
Future<({DateTime? day})?> _showDueDatePicker(
  BuildContext context, {
  required DateTime? value,
  required DateTime now,
}) async {
  final l10n = context.l10n;
  final local = now.toLocal();
  DateTime day(int offset) =>
      DateTime(local.year, local.month, local.day + offset);

  final picked = await showTTPicker<({DateTime? day, bool calendar})>(
    context: context,
    title: l10n.tdtDue,
    builder: (context, title) {
      Widget quick(String label, int offset) => TTOptionRow(
        label: label,
        trailingText: formatDate(
          day(offset),
          DateFormat.MMMEd(l10n.localeName),
        ),
        selected: _isSameDay(value, day(offset)),
        onTap: () =>
            Navigator.pop(context, (day: day(offset), calendar: false)),
      );
      final rows = [
        quick(l10n.dsInputToday, 0),
        quick(l10n.dsInputTomorrow, 1),
        quick(l10n.dsInputNextWeek, 7),
        TTOptionRow(
          label: l10n.dsInputNoDate,
          selected: value == null,
          onTap: () => Navigator.pop(context, (day: null, calendar: false)),
        ),
        TTOptionRow(
          label: l10n.dsInputPickDate,
          leading: Icon(
            AppIcons.calendar,
            size: AppIconSizes.md,
            color: context.colors.textPrimary,
          ),
          onTap: () => Navigator.pop(context, (day: null, calendar: true)),
        ),
      ];
      return TTPickerBody(
        title: title,
        itemCount: rows.length,
        itemBuilder: (_, index) => rows[index],
      );
    },
  );
  if (picked == null || !context.mounted) return null;
  if (!picked.calendar) return (day: picked.day);
  final date = await showDatePicker(
    context: context,
    initialDate: value ?? day(0),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100, 12, 31),
    currentDate: day(0),
  );
  return date == null ? null : (day: date);
}

/// One ruled line: what it is, then its value. Under each other when the text
/// is large.
class _Property extends StatelessWidget {
  const _Property({
    required this.label,
    required this.value,
    this.spoken,
    this.onTap,
  });

  static const double _labelWidth = 104;
  static const double _minHeight = 48;

  final String label;
  final Widget value;

  /// Read instead of [value].
  final String? spoken;

  /// Gets the context of the line, which the choices are anchored to.
  final ValueChanged<BuildContext>? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 13;
    final title = Text(
      label,
      style: context.type.label.copyWith(color: colors.textTertiary),
    );
    final theme = Theme.of(context);
    // The due date and the priority are set in the label role; as values they
    // take the size of the other lines.
    final set = Theme(
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values,
          context.type.copyWith(label: context.type.body),
        ],
      ),
      child: value,
    );
    final said = spoken == null
        ? set
        : Semantics(label: spoken, excludeSemantics: true, child: set);
    final line = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
        child: Row(
          children: [
            if (stacked)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpace.x1,
                  children: [title, said],
                ),
              )
            else ...[
              SizedBox(width: _labelWidth, child: title),
              const SizedBox(width: AppSpace.x3),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: said,
                ),
              ),
            ],
            if (onTap != null) ...[
              const SizedBox(width: AppSpace.x2),
              Icon(
                AppIcons.chevronDown,
                size: AppIconSizes.md,
                color: colors.textTertiary,
              ),
            ],
          ],
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: onTap != null ? true : null,
        child: onTap == null
            ? line
            : Builder(
                builder: (context) =>
                    TTTappable(onTap: () => onTap!(context), child: line),
              ),
      ),
    );
  }
}

class _Plain extends StatelessWidget {
  const _Plain(this.text, {this.quiet = false});

  final String text;
  final bool quiet;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.type.body.tabular.copyWith(
      color: quiet ? context.colors.textSecondary : null,
    ),
  );
}

class _Person extends StatelessWidget {
  const _Person({
    required this.name,
    required this.uid,
    required this.workspace,
  });

  static const double _avatarSize = 24;

  final String name;
  final String? uid;
  final WorkspaceContext workspace;

  @override
  Widget build(BuildContext context) {
    final member = workspace.memberById(uid);
    if (member == null) return _Plain(name, quiet: true);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.x2,
      children: [
        ExcludeSemantics(
          child: TTAvatar(name: name, imageUrl: member.pfp, size: _avatarSize),
        ),
        Flexible(child: _Plain(name)),
      ],
    );
  }
}

/// The due date in words, with the day itself where the words leave it out.
class _Due extends StatelessWidget {
  const _Due({required this.task, required this.now});

  final TaskModel task;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dueAt = task.dueAt;
    if (dueAt == null) return _Plain(l10n.dsInputNoDate, quiet: true);
    final completed = task.taskStatus.isCompleted;
    final needsDay = switch (DueDescriptor.of(
      dueAt,
      now,
      completed: completed,
    )) {
      Overdue() || DueToday() || DueTomorrow() => true,
      _ => false,
    };
    return Wrap(
      spacing: AppSpace.x2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DueChip(dueAt: dueAt, now: now, completed: completed),
        if (needsDay)
          Text(
            formatDate(dueAt, DateFormat.MMMEd(l10n.localeName)),
            style: context.type.body.tabular.copyWith(
              color: context.colors.textTertiary,
            ),
          ),
      ],
    );
  }
}
