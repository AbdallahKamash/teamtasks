import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/due_now.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';

/// A task of the user's own on the Today screen.
class TodayRow extends ConsumerWidget {
  const TodayRow({super.key, required this.task, this.toReview = false});

  final TaskModel task;

  /// Under review the task is assigned to the reviewer, so the row names who
  /// handed it in. Only then are the members of the workspace read.
  final bool toReview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The name arrives when it arrives; the row does not wait for it.
    final worker = toReview
        ? ref.watch(
            workspaceContextProvider(
              task.workspaceId,
            ).select((w) => w.value?.memberById(task.workerId)),
          )
        : null;
    return TaskRow(
      task: task,
      now: watchDueNow(ref, task),
      showAssignee: false,
      trailing: worker == null ? null : _Submitter(worker),
      onTap: () => unawaited(context.push<void>(AppRoutes.taskDetail(task.id))),
    );
  }
}

/// Who handed the task in, at the end of a row to review.
class _Submitter extends StatelessWidget {
  const _Submitter(this.worker);

  static const double _size = 24;

  final WorkspaceMemberModel worker;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.tdySubmittedBy(worker.displayName),
    excludeSemantics: true,
    child: TTAvatar(
      name: worker.displayName,
      imageUrl: worker.pfp,
      size: _size,
    ),
  );
}
