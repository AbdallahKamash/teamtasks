import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_access.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_reject_sheet.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_text.dart';

/// Whether [DetailActions] has anything to offer the current user.
bool hasDetailActions(WorkspaceContext workspace, TaskModel task) {
  final permissions = workspace.accessTo(task);
  return permissions.canSubmit || permissions.canReview;
}

/// The one thing the current user has to do with this task: hand in the work,
/// or decide on it.
class DetailActions extends ConsumerStatefulWidget {
  const DetailActions({
    super.key,
    required this.task,
    required this.workspace,
    this.expand = false,
  });

  final TaskModel task;
  final WorkspaceContext workspace;

  /// Fills the width, for the bar at the bottom of a phone.
  final bool expand;

  @override
  ConsumerState<DetailActions> createState() => _DetailActionsState();
}

enum _Action { submit, approve }

class _DetailActionsState extends ConsumerState<DetailActions> {
  _Action? _running;

  TaskModel get _task => widget.task;

  TaskDetailViewModel get _actions =>
      ref.read(taskDetailViewModelProvider(_task.id).notifier);

  Future<bool> _run(_Action action, Future<bool> Function() call) async {
    setState(() => _running = action);
    try {
      final done = await call();
      if (done) unawaited(AppHaptics.selection());
      return done;
    } finally {
      if (mounted) setState(() => _running = null);
    }
  }

  /// The buttons, and with them this state, are gone as soon as the task has
  /// changed, often before the call returns.
  void _tell(String message, {TTSnackTone tone = TTSnackTone.neutral}) {
    if (mounted) {
      TTSnackbar.show(context, message, tone: tone);
    } else {
      TTSnackbar.showGlobal(message, tone: tone);
    }
  }

  Future<void> _submit(BuildContext anchor) async {
    final l10n = context.l10n;
    String? reviewerId;
    final direct = widget.workspace.completesDirectly;
    if (!direct && widget.workspace.reviewers.length > 1) {
      reviewerId = await _pickReviewer(anchor);
      if (reviewerId == null || !mounted) return;
    }
    try {
      final done = await _run(
        _Action.submit,
        () => _actions.submit(_task, reviewerId: reviewerId),
      );
      if (!done) return;
      _tell(
        direct ? l10n.taskCompletedToast : l10n.taskSubmittedToast,
        tone: TTSnackTone.success,
      );
    } on NoReviewerAvailable {
      if (!mounted) return;
      await showTTDialog<void>(
        context,
        title: l10n.tdtNoReviewerTitle,
        builder: (_) => Text(l10n.tdtNoReviewerMessage),
        actions: (context, {required stacked}) => [
          TTButton(
            label: l10n.closeLabel,
            expand: stacked,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
  }

  Future<String?> _pickReviewer(BuildContext anchor) {
    final l10n = context.l10n;
    final workspace = widget.workspace;
    final reviewers = workspace.reviewers;
    return showTTPicker<String>(
      context: anchor,
      title: l10n.tdtPickReviewer,
      builder: (context, title) => TTPickerBody(
        // A popover has no field above it that would say what is asked.
        title: title ?? l10n.tdtPickReviewer,
        itemCount: reviewers.length,
        itemBuilder: (context, index) {
          final reviewer = reviewers[index];
          final name = personName(l10n, workspace, reviewer.uid);
          return TTOptionRow(
            label: name,
            subtitle: workspace.workspace.roles?[reviewer.roleId],
            leading: TTAvatar(name: name, imageUrl: reviewer.pfp),
            onTap: () => Navigator.pop(context, reviewer.uid),
          );
        },
      ),
    );
  }

  Future<void> _approve() async {
    final taskId = _task.id;
    // The message outlives this screen, so Undo cannot rely on it.
    final container = ProviderScope.containerOf(context, listen: false);
    final message = context.l10n.taskApprovedToast;
    final undoLabel = context.l10n.undoLabel;
    void undo() => unawaited(
      container
          .read(taskDetailViewModelProvider(taskId).notifier)
          .undoApprove(taskId),
    );

    final done = await _run(_Action.approve, () => _actions.approveTask(_task));
    if (!done) return;
    if (mounted) {
      TTSnackbar.undo(context, message, onUndo: undo);
    } else {
      TTSnackbar.showGlobal(message, actionLabel: undoLabel, onAction: undo);
    }
  }

  Future<void> _reject() async {
    final message = context.l10n.taskRejectedToast;
    final task = _task;
    // The sheet may outlive the buttons when the task changes meanwhile.
    final container = ProviderScope.containerOf(context, listen: false);
    final rejected = await showRejectSheet(
      context,
      onReject: (reason) => container
          .read(taskDetailViewModelProvider(task.id).notifier)
          .rejectTask(task, reason),
    );
    if (!rejected) return;
    unawaited(AppHaptics.selection());
    _tell(message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final permissions = widget.workspace.accessTo(_task);
    final busy =
        _running != null ||
        ref.watch(
          taskDetailViewModelProvider(_task.id).select((state) => state.isBusy),
        );

    if (permissions.canSubmit) {
      final button = Builder(
        builder: (anchor) => TTButton(
          label: widget.workspace.completesDirectly
              ? l10n.tdtMarkDone
              : l10n.tdtSubmit,
          size: TTButtonSize.lg,
          expand: widget.expand,
          loading: _running == _Action.submit,
          onPressed: busy && _running != _Action.submit
              ? null
              : () => unawaited(_submit(anchor)),
        ),
      );
      return widget.expand
          ? button
          : Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: button,
            );
    }
    if (!permissions.canReview) return const SizedBox.shrink();

    return _Pair(
      expand: widget.expand,
      labels: [l10n.taskDetailApproveButton, l10n.taskDetailRejectButton],
      children: [
        TTButton(
          label: l10n.taskDetailApproveButton,
          size: TTButtonSize.lg,
          expand: widget.expand,
          loading: _running == _Action.approve,
          onPressed: busy && _running != _Action.approve
              ? null
              : () => unawaited(_approve()),
        ),
        TTButton(
          label: l10n.taskDetailRejectButton,
          variant: TTButtonVariant.secondary,
          size: TTButtonSize.lg,
          expand: widget.expand,
          onPressed: busy ? null : () => unawaited(_reject()),
        ),
      ],
    );
  }
}

/// Two buttons beside each other, or under each other where a label would be
/// cut.
class _Pair extends StatelessWidget {
  const _Pair({
    required this.children,
    required this.labels,
    required this.expand,
  });

  final List<Widget> children;
  final List<String> labels;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    if (!expand) {
      return Wrap(
        spacing: AppSpace.x3,
        runSpacing: AppSpace.x2,
        children: children,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final room =
            (constraints.maxWidth - AppSpace.x3) / 2 -
            2 * TTButtonSize.lg.horizontalPadding;
        final fits = labels.every((label) => _width(context, label) <= room);
        if (!fits) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpace.x2,
            children: children,
          );
        }
        return Row(
          spacing: AppSpace.x3,
          children: [for (final child in children) Expanded(child: child)],
        );
      },
    );
  }

  static double _width(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: context.type.bodyStrong),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble();
  }
}
