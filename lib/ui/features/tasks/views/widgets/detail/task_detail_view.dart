import 'dart:async';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/activity_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/view_models/local_task_changes.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_access.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_flow.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_actions.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_activity.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_checklist.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_composer.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_header.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_properties.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_skeleton.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/written_text.dart';

/// Decides what there is to show for one task, and frames it as a page or as
/// a pane. Give it the task id as key: it keeps what the user types.
class TaskDetailView extends ConsumerStatefulWidget {
  const TaskDetailView({
    super.key,
    required this.taskId,
    required this.embedded,
    required this.onClose,
  });

  final String taskId;
  final bool embedded;
  final VoidCallback? onClose;

  @override
  ConsumerState<TaskDetailView> createState() => _TaskDetailViewState();
}

enum _MenuAction { edit, delete }

class _TaskDetailViewState extends ConsumerState<TaskDetailView> {
  /// The task as last seen. Tells a task that went away from one that was
  /// never there.
  TaskModel? _seen;

  /// The user is deleting it, so that it goes away is no news.
  bool _deleting = false;

  void _leave() {
    if (widget.embedded) {
      widget.onClose?.call();
    } else {
      context.go(AppRoutes.tasks);
    }
  }

  Future<void> _delete(TaskModel task) async {
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.taskDetailDeleteTitle,
      message: l10n.taskDetailDeleteMessage,
      confirmLabel: l10n.deleteLabel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    final deleted = await ref
        .read(taskDetailViewModelProvider(task.id).notifier)
        .deleteTask(task);
    if (!mounted) return;
    if (!deleted) {
      setState(() => _deleting = false);
      return;
    }
    TTSnackbar.success(context, l10n.taskDeletedToast);
    if (!widget.embedded && context.canPop()) {
      context.pop();
    } else {
      _leave();
      // In case the pane stays.
      setState(() => _deleting = false);
    }
  }

  void _retry(String? workspaceId) {
    ref.invalidate(taskProvider(widget.taskId));
    if (workspaceId == null) return;
    ref
      ..invalidate(workspaceMembersProvider(workspaceId))
      ..invalidate(rolePermissionsProvider(workspaceId))
      ..invalidate(workspaceContextProvider(workspaceId));
  }

  static bool _isRefusal(Object? error) =>
      error is NotAWorkspaceMember ||
      (error is FirebaseException && error.code == 'permission-denied');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final live = ref.watch(taskProvider(widget.taskId));
    if (live.value case final task?) _seen = task;
    final task = live.value ?? (_deleting ? _seen : null);

    final workspaceId = (task ?? _seen)?.workspaceId;
    final access = workspaceId == null
        ? null
        : ref.watch(workspaceContextProvider(workspaceId));
    final workspace = access?.value;
    if (access != null &&
        (_isRefusal(access.error) ||
            (workspace != null && workspace.me == null))) {
      return _state(
        TTEmptyState(
          icon: AppIcons.lock,
          title: l10n.tdtNoAccessTitle,
          message: l10n.tdtNoAccessMessage,
          actionLabel: l10n.tdtBackToTasks,
          onAction: _leave,
        ),
      );
    }
    if (task == null && live.hasValue) {
      return _state(
        TTEmptyState(
          icon: AppIcons.tasks,
          title: l10n.tdtDeletedTitle,
          message: _seen == null
              ? l10n.tdtDeletedUnseenMessage
              : l10n.tdtDeletedMessage,
          actionLabel: l10n.tdtBackToTasks,
          onAction: _leave,
        ),
      );
    }
    if (task == null || workspace == null) {
      final failed = task == null ? live.hasError : access!.hasError;
      return _state(
        failed
            ? TTErrorState(
                message: l10n.tdtLoadError,
                onRetry: () => _retry(workspaceId),
              )
            : const DetailSkeleton(),
      );
    }
    return _document(task, workspace);
  }

  Widget _state(Widget child) =>
      _Frame(embedded: widget.embedded, onClose: widget.onClose, child: child);

  Widget _document(TaskModel task, WorkspaceContext workspace) {
    final l10n = context.l10n;
    final permissions = workspace.accessTo(task);
    final busy =
        _deleting ||
        ref.watch(
          taskDetailViewModelProvider(
            widget.taskId,
          ).select((state) => state.isBusy),
        );
    final menu = [
      if (permissions.canEdit)
        TTMenuItem(
          value: _MenuAction.edit,
          label: l10n.taskDetailEditTooltip,
          icon: AppIcons.edit,
        ),
      if (permissions.canDelete)
        TTMenuItem(
          value: _MenuAction.delete,
          label: l10n.taskDetailDeleteTooltip,
          icon: AppIcons.delete,
          destructive: true,
        ),
    ];
    final hasActions = hasDetailActions(workspace, task);
    final actionsInBar =
        !widget.embedded && context.windowClass == WindowClass.compact;
    Widget actions({required bool expand}) =>
        DetailActions(task: task, workspace: workspace, expand: expand);

    return _Frame(
      embedded: widget.embedded,
      onClose: widget.onClose,
      title: workspace.workspace.name,
      menu: menu.isEmpty
          ? null
          : TTMenuButton<_MenuAction>(
              label: l10n.tdtTaskOptions,
              items: busy ? const [] : menu,
              onSelected: (action) => switch (action) {
                _MenuAction.edit => unawaited(
                  context.push(AppRoutes.taskEdit(task.id)),
                ),
                _MenuAction.delete => unawaited(_delete(task)),
              },
            ),
      bottomBar: hasActions && actionsInBar
          ? _ActionBar(child: actions(expand: true))
          : null,
      child: _Document(
        task: task,
        workspace: workspace,
        busy: busy,
        embedded: widget.embedded,
        hasBottomBar: hasActions && actionsInBar,
        actions: hasActions && !actionsInBar ? actions(expand: false) : null,
      ),
    );
  }
}

/// A page with its own bars, or a pane that leaves the screen around it alone.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.embedded,
    required this.onClose,
    required this.child,
    this.title = '',
    this.menu,
    this.bottomBar,
  });

  final bool embedded;
  final VoidCallback? onClose;

  /// The workspace, small like the running head of a book: the title of the
  /// page is the task's own.
  final String title;
  final Widget? menu;
  final Widget? bottomBar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (embedded) {
      return Material(
        color: context.colors.canvas,
        // Scrolling here must not mark the bar of the screen around it.
        child: NotificationListener<ScrollNotification>(
          onNotification: (_) => true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PaneBar(title: title, menu: menu, onClose: onClose),
              Expanded(child: child),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: TTTopBar.small(
        title: title,
        actions: [?menu],
        quiet: true,
        reading: true,
      ),
      body: child,
      bottomNavigationBar: bottomBar,
    );
  }
}

class _PaneBar extends StatelessWidget {
  const _PaneBar({
    required this.title,
    required this.menu,
    required this.onClose,
  });

  final String title;
  final Widget? menu;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final margin = AppBreakpoints.margin(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: TTTopBar.minHeight),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: margin,
          end: margin - TTTopBar.iconInset,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.type.label,
              ),
            ),
            ?menu,
            TTIconButton(
              icon: AppIcons.close,
              label: context.l10n.closeLabel,
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.canvas,
      border: Border(top: BorderSide(color: context.colors.line)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppBreakpoints.margin(context),
          vertical: AppSpace.x3,
        ),
        child: child,
      ),
    ),
  );
}

/// The scrolling document.
///
/// The composer ends it. While the on-screen keyboard is open for a comment,
/// the composer stays above the keyboard and the document scrolls behind it.
class _Document extends ConsumerStatefulWidget {
  const _Document({
    required this.task,
    required this.workspace,
    required this.busy,
    required this.embedded,
    required this.hasBottomBar,
    required this.actions,
  });

  final TaskModel task;
  final WorkspaceContext workspace;
  final bool busy;
  final bool embedded;
  final bool hasBottomBar;
  final Widget? actions;

  @override
  ConsumerState<_Document> createState() => _DocumentState();
}

class _DocumentState extends ConsumerState<_Document>
    with WidgetsBindingObserver {
  /// How much of the room above the keyboard the composer may take.
  static const double _pinnedShare = 0.75;

  final _scroll = ScrollController();
  final _comment = TextEditingController();
  final _commentFocus = FocusNode();

  /// Lets the composer move between its two places without losing the focus.
  final _composerKey = GlobalKey();
  bool _keyboardOpen = false;
  bool _pinned = false;

  /// Whether the status shown is news from somebody else.
  bool _statusIsNews = false;

  /// The parts of the document, each with what it was built from.
  final _parts = <String, ({Object inputs, Widget part})>{};

  /// The part [name] as it is, unless one of its [inputs] has changed: a tick
  /// in the checklist is a new task, but no reason to build the timeline.
  Widget _part(String name, Object inputs, Widget Function() build) {
    final last = _parts[name];
    if (last != null && last.inputs == inputs) return last.part;
    final part = build();
    _parts[name] = (inputs: inputs, part: part);
    return part;
  }

  @override
  void didUpdateWidget(_Document old) {
    super.didUpdateWidget(old);
    if (old.task.taskStatus != widget.task.taskStatus) {
      _statusIsNews = !ref.read(localTaskChangesProvider).active;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _commentFocus.addListener(_updatePinned);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _keyboardOpen = View.of(context).viewInsets.bottom > 0;
  }

  @override
  void didChangeMetrics() {
    _keyboardOpen = View.of(context).viewInsets.bottom > 0;
    _updatePinned();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    _comment.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _updatePinned() {
    final pinned = _keyboardOpen && _commentFocus.hasFocus;
    if (pinned == _pinned || !mounted) return;
    setState(() => _pinned = pinned);
    if (!pinned) return;
    // The latest comments are what is being answered.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<bool> _send(String body) => ref
      .read(taskDetailViewModelProvider(widget.task.id).notifier)
      .addComment(widget.task, body);

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final workspace = widget.workspace;
    final permissions = workspace.accessTo(task);
    // All the flow needs of the timeline.
    final rejection = ref.watch(
      taskActivityProvider(task.id).select(
        (activity) => activity.value
            ?.where((entry) => entry.type == TaskActivityType.rejected)
            .lastOrNull,
      ),
    );
    final head = task.copyWith(checklist: const [], updatedAt: null);
    TaskFlow flow() => TaskFlow.of(task, workspace, activity: [?rejection]);
    final composer = permissions.canComment
        ? _part(
            'composer',
            task.id,
            () => DetailComposer(
              key: _composerKey,
              controller: _comment,
              focusNode: _commentFocus,
              onSend: _send,
            ),
          )
        : null;
    const gap = SliverToBoxAdapter(child: SizedBox(height: AppSpace.x8));

    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          Expanded(
            child: CustomScrollView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: _part(
                    'header',
                    (head, workspace, rejection, _statusIsNews),
                    () => DetailHeader(
                      task: task,
                      workspace: workspace,
                      flow: flow(),
                      announceStatus: _statusIsNews,
                    ),
                  ),
                ),
                if (widget.actions case final actions?)
                  SliverToBoxAdapter(
                    child: TTPage(
                      reading: true,
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpace.x6),
                        child: actions,
                      ),
                    ),
                  ),
                gap,
                SliverToBoxAdapter(
                  child: TTPage(
                    reading: true,
                    child: _part(
                      'properties',
                      (head, workspace, rejection, widget.busy),
                      () => DetailProperties(
                        task: task,
                        workspace: workspace,
                        flow: flow(),
                        busy: widget.busy,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _Description(
                    text: task.description,
                    onAdd: permissions.canEdit
                        ? () => unawaited(
                            context.push(AppRoutes.taskEdit(task.id)),
                          )
                        : null,
                  ),
                ),
                if (task.checklist.isNotEmpty || permissions.canEditChecklist)
                  gap,
                DetailChecklist(
                  task: task,
                  canEdit: permissions.canEditChecklist,
                  busy: widget.busy,
                ),
                gap,
                _part('activity', (
                  task.id,
                  workspace,
                ), () => DetailActivity(taskId: task.id, workspace: workspace)),
                if (composer != null && !_pinned)
                  SliverToBoxAdapter(
                    child: TTPage(
                      reading: true,
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpace.x4),
                        child: composer,
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height:
                        AppSpace.x8 +
                        (widget.hasBottomBar
                            ? 0
                            : MediaQuery.viewPaddingOf(context).bottom),
                  ),
                ),
              ],
            ),
          ),
          if (composer != null && _pinned)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * _pinnedShare,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.canvas,
                  border: Border(top: BorderSide(color: context.colors.line)),
                ),
                child: SingleChildScrollView(
                  // Starts at the field and its button, whatever is above them.
                  reverse: true,
                  primary: false,
                  child: TTPage(
                    reading: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpace.x2,
                      ),
                      child: composer,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({required this.text, required this.onAdd});

  final String text;

  /// Null when the user may not write one.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final body = text.trim();
    if (body.isEmpty && onAdd == null) return const SizedBox.shrink();
    return TTPage(
      reading: true,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpace.x6),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: body.isEmpty
              ? TTButton(
                  label: context.l10n.tdtAddDescription,
                  icon: AppIcons.add,
                  variant: TTButtonVariant.secondary,
                  size: TTButtonSize.sm,
                  onPressed: onAdd,
                )
              : SelectionArea(
                  child: WrittenText(body, style: context.type.body),
                ),
        ),
      ),
    );
  }
}
