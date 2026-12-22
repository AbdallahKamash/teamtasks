import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/due_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/review_chain.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_flow.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_text.dart';

/// The head of the document: title, one line about its state, and the chain
/// of people it passes through.
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.task,
    required this.workspace,
    required this.flow,
    required this.now,
    this.actions,
  });

  final TaskModel task;
  final WorkspaceContext workspace;
  final TaskFlow flow;
  final DateTime now;

  /// Closes the head on wide layouts.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rejected = task.taskStatus == TaskStatus.rejected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TTPage(
          reading: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.x2),
              Semantics(
                header: true,
                child: Text(
                  task.title.orPlaceholder(l10n.taskDetailTitleFallback),
                  style: context.type.title,
                ),
              ),
              const SizedBox(height: AppSpace.x3),
              _MetaLine(task: task, now: now),
              const SizedBox(height: AppSpace.x8),
              _Chain(flow: flow, workspace: workspace),
            ],
          ),
        ),
        if (rejected) ...[
          const SizedBox(height: AppSpace.x5),
          TTPage(
            reading: true,
            padded: false,
            child: _RejectionBanner(
              task: task,
              flow: flow,
              workspace: workspace,
            ),
          ),
        ],
        if (actions case final actions?) ...[
          const SizedBox(height: AppSpace.x6),
          TTPage(reading: true, child: actions),
        ],
      ],
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.task, required this.now});

  final TaskModel task;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    // One signal per line: an overdue date before a rejected status before a
    // very urgent priority, as in the task rows.
    final overdue = task.isOverdue(now);
    final rejected = task.taskStatus == TaskStatus.rejected;
    return Wrap(
      spacing: AppSpace.x5,
      runSpacing: AppSpace.x2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        InInk(
          when: overdue,
          child: StatusLabel(status: task.taskStatus),
        ),
        InInk(
          when: overdue || rejected,
          child: PriorityMark(
            priority: task.priority,
            showLabel: true,
            muted: task.taskStatus.isCompleted,
          ),
        ),
        if (task.dueAt != null)
          DueChip(
            dueAt: task.dueAt,
            now: now,
            completed: task.taskStatus.isCompleted,
          ),
      ],
    );
  }
}

class _Chain extends StatelessWidget {
  const _Chain({required this.flow, required this.workspace});

  final TaskFlow flow;
  final WorkspaceContext workspace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rejected = flow.status == TaskStatus.rejected;
    final worker = personName(
      l10n,
      workspace,
      flow.workerId,
      whenNone: flow.status.canWorkerSubmit ? null : l10n.tdtUnknownPerson,
    );
    final chain = ReviewChain(
      currentIndex: flow.currentIndex,
      stops: [
        for (final stop in flow.stops)
          switch (stop) {
            FlowStop.assigned => ChainStop(
              label: l10n.tdtChainAssigned,
              person: worker,
              glyphStatus: TaskStatus.assigned,
            ),
            FlowStop.submitted => ChainStop(
              label: l10n.tdtChainSubmitted,
              glyphStatus: TaskStatus.submittedForReview,
            ),
            FlowStop.review => ChainStop(
              label: switch (flow.status) {
                TaskStatus.completed => l10n.tdtChainReviewed,
                TaskStatus.rejected => l10n.tdtChainRejected,
                _ => l10n.tdtChainReview,
              },
              person: reviewerLabel(context, flow, workspace),
              glyphStatus: rejected
                  ? TaskStatus.rejected
                  : TaskStatus.underReview,
            ),
            FlowStop.done => ChainStop(
              label: l10n.tdtChainDone,
              glyphStatus: TaskStatus.completed,
            ),
          },
      ],
    );
    if (!rejected) return chain;
    // The chain would say that it waits for the reviewer.
    return Semantics(
      container: true,
      label: l10n.tdtChainRejectedSemantics(
        flow.currentIndex + 1,
        flow.stops.length,
        worker,
      ),
      excludeSemantics: true,
      child: chain,
    );
  }
}

/// The reviewer by name or, while that is open, by role. Null when neither is
/// known.
String? reviewerLabel(
  BuildContext context,
  TaskFlow flow,
  WorkspaceContext workspace,
) {
  final l10n = context.l10n;
  if (flow.reviewerId case final id?) return personName(l10n, workspace, id);
  final role = flow.reviewerRole;
  if (role == null) return null;
  return flow.reviewVacant ? l10n.tdtRoleVacant(isolated(role)) : role;
}

class _RejectionBanner extends StatelessWidget {
  const _RejectionBanner({
    required this.task,
    required this.flow,
    required this.workspace,
  });

  final TaskModel task;
  final TaskFlow flow;
  final WorkspaceContext workspace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reason = TaskDetailViewModel.rejectionReasonOf(task);
    final by = flow.rejectedBy == null
        ? null
        : isolated(personName(l10n, workspace, flow.rejectedBy));
    return TTBanner(
      tone: TTBannerTone.signal,
      message: switch ((by, reason)) {
        (final by?, final reason?) => l10n.tdtRejectedByBecause(
          by,
          isolated(reason),
        ),
        (null, final reason?) => l10n.tdtRejectedBecause(isolated(reason)),
        (final by?, null) => l10n.tdtRejectedBy(by),
        (null, null) => l10n.tdtRejectedNoReason,
      },
    );
  }
}
