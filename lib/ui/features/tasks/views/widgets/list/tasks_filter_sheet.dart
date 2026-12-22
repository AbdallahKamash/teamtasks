import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/services/task_query.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_text.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_list_labels.dart';

/// Lets the user change [query] and returns the result, or null when they
/// close the sheet without applying it.
///
/// Offers only what can narrow [tab] down: everything in Done is completed, so
/// status and due date say nothing there. [members] are the possible
/// assignees on the "Assigned by me" tab, and [uid] is the user among them.
Future<TaskQuery?> showTasksFilterSheet(
  BuildContext context, {
  required TasksTab tab,
  required TaskQuery query,
  required List<WorkspaceMemberModel> members,
  required String? uid,
}) => showTTSheet<TaskQuery>(
  context,
  title: context.l10n.tslFilterTitle,
  builder: (_) =>
      _FilterForm(tab: tab, initial: query, members: members, uid: uid),
);

class _FilterForm extends StatefulWidget {
  const _FilterForm({
    required this.tab,
    required this.initial,
    required this.members,
    required this.uid,
  });

  final TasksTab tab;
  final TaskQuery initial;
  final List<WorkspaceMemberModel> members;
  final String? uid;

  @override
  State<_FilterForm> createState() => _FilterFormState();
}

class _FilterFormState extends State<_FilterForm> {
  late TaskQuery _query = widget.initial;

  void _set(TaskQuery query) => setState(() => _query = query);

  static Set<T> _with<T>(Set<T> set, T value, bool on) =>
      on ? {...set, value} : ({...set}..remove(value));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final open = widget.tab != TasksTab.done;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (open)
          _ChipGroup(
            title: l10n.tslStatus,
            chips: [
              for (final status in TaskStatus.values)
                if (!status.isCompleted)
                  TTChip(
                    label: status.localizedLabel(l10n),
                    selected: _query.statuses.contains(status),
                    onSelected: (on) => _set(
                      _query.copyWith(
                        statuses: _with(_query.statuses, status, on),
                      ),
                    ),
                  ),
            ],
          ),
        _ChipGroup(
          title: l10n.tslPriority,
          chips: [
            for (final priority in TaskPriority.values.reversed)
              TTChip(
                label: priority.localizedLabel(l10n),
                selected: _query.priorities.contains(priority),
                onSelected: (on) => _set(
                  _query.copyWith(
                    priorities: _with(_query.priorities, priority, on),
                  ),
                ),
              ),
          ],
        ),
        if (open)
          _ChipGroup(
            title: l10n.tslDue,
            chips: [
              for (final window in DueWindow.values)
                TTChip(
                  label: window.label(l10n),
                  selected: _query.due.contains(window),
                  onSelected: (on) =>
                      _set(_query.copyWith(due: _with(_query.due, window, on))),
                ),
            ],
          ),
        if (widget.tab == TasksTab.assigned)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.x5),
            child: TTSelect<String>(
              label: l10n.tslAssignee,
              value: _query.assigneeId,
              allowNone: true,
              noneLabel: l10n.tslAnyone,
              options: [
                for (final member in widget.members)
                  TTOption(
                    value: member.uid,
                    label: member.uid == widget.uid
                        ? l10n.taskAssigneeSelfSuffix(
                            isolated(member.displayName),
                          )
                        : member.displayName,
                    leading: TTAvatar(
                      name: member.displayName,
                      imageUrl: member.pfp,
                      size: AppSpace.x6,
                    ),
                  ),
              ],
              onChanged: (uid) => _set(
                uid == null
                    ? _query.copyWith(clearAssignee: true)
                    : _query.copyWith(assigneeId: uid),
              ),
            ),
          ),
        Row(
          spacing: AppSpace.x3,
          children: [
            Expanded(
              child: TTButton(
                label: l10n.tslReset,
                variant: TTButtonVariant.secondary,
                expand: true,
                onPressed: _query.activeFilterCount == 0
                    ? null
                    : () => _set(TaskQuery(text: _query.text)),
              ),
            ),
            Expanded(
              child: TTButton(
                label: l10n.tslApply,
                expand: true,
                onPressed: () => Navigator.pop(context, _query),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({required this.title, required this.chips});

  final String title;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.x4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: context.type.label)),
        Wrap(
          spacing: AppSpace.x2,
          // At normal text sizes a chip's target is taller than the chip, which
          // already keeps the lines apart.
          runSpacing: MediaQuery.textScalerOf(context).scale(1) > 1.3
              ? AppSpace.x2
              : 0,
          children: chips,
        ),
      ],
    ),
  );
}
