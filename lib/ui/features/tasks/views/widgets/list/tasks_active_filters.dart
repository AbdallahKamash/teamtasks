import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/services/task_query.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_text.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_list_labels.dart';

/// What the list is narrowed down to, one removable chip each, and how many
/// tasks are left.
class TasksActiveFilters extends StatelessWidget {
  const TasksActiveFilters({
    super.key,
    required this.query,
    required this.assigneeName,
    required this.resultCount,
    required this.onChanged,
    required this.onClear,
  });

  final TaskQuery query;
  final String? assigneeName;

  /// Null while the tasks are loading.
  final int? resultCount;

  /// Receives the query without the removed filter.
  final ValueChanged<TaskQuery> onChanged;
  final VoidCallback onClear;

  static Set<T> _without<T>(Set<T> set, T value) => {...set}..remove(value);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final margin = AppBreakpoints.margin(context);
    final count = resultCount;
    final chips = <(String, TaskQuery)>[
      if (query.text.isNotEmpty)
        (l10n.tslSearchChip(isolated(query.text)), query.copyWith(text: '')),
      for (final status in query.statuses)
        (
          status.localizedLabel(l10n),
          query.copyWith(statuses: _without(query.statuses, status)),
        ),
      for (final priority in query.priorities)
        (
          priority.localizedLabel(l10n),
          query.copyWith(priorities: _without(query.priorities, priority)),
        ),
      if (query.assigneeId != null)
        (
          assigneeName ?? l10n.taskDetailMemberUnavailable,
          query.copyWith(clearAssignee: true),
        ),
      for (final window in query.due)
        (window.label(l10n), query.copyWith(due: _without(query.due, window))),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TTChipRow(
                  padding: EdgeInsetsDirectional.only(
                    start: margin,
                    end: AppSpace.x3,
                  ),
                  children: [
                    for (final (label, rest) in chips)
                      _RemovableChip(
                        key: ValueKey(label),
                        label: label,
                        onRemove: () => onChanged(rest),
                      ),
                  ],
                ),
              ),
              Padding(
                // The text of the button, not its edge, sits on the margin.
                padding: EdgeInsetsDirectional.only(
                  end: margin - TTButtonSize.sm.horizontalPadding,
                ),
                child: TTButton(
                  label: l10n.clearLabel,
                  semanticLabel: l10n.tslClearFilters,
                  variant: TTButtonVariant.ghost,
                  size: TTButtonSize.sm,
                  onPressed: onClear,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: margin,
              vertical: AppSpace.x1,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                count == null ? '' : l10n.tslResults(count),
                style: context.type.caption.tabular,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemovableChip extends StatelessWidget {
  const _RemovableChip({
    super.key,
    required this.label,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: context.l10n.tslRemoveFilter(label),
    onTap: onRemove,
    excludeSemantics: true,
    child: TTChip(
      label: label,
      icon: AppIcons.close,
      // Filled, a row of these would outweigh the tasks below it.
      selected: false,
      onSelected: (_) => onRemove(),
    ),
  );
}
