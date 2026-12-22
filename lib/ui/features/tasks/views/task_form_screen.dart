import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_date_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/features/tasks/view_models/add_task_view_model.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_rules.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_saver.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/form/checklist_editor.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/form/task_field_pickers.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/form/task_form_states.dart';

/// Every field of a task, to create one or to edit the one with [taskId].
class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.taskId});

  /// Null to create one.
  final String? taskId;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

/// The fields that can be wrong, in the order they appear.
enum _Field { title, description, assignee, checklist }

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  /// Below this visible height nothing but the button stays pinned.
  static const double _tightHeight = 480;

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _newStep = TextEditingController();

  final _titleFocus = FocusNode();
  final _descriptionFocus = FocusNode();

  /// Only finds the select's own focus node; takes no focus itself.
  final _assigneeFocus = FocusNode(canRequestFocus: false, skipTraversal: true);

  final _keys = {for (final field in _Field.values) field: GlobalKey()};
  final _checklist = GlobalKey<ChecklistEditorState>();

  /// The fields whose mistakes are shown: those the user has left, and all of
  /// them after an attempt to save.
  final _checked = <_Field>{};

  /// The assignee somebody else's change made impossible.
  String? _rejectedAssignee;
  String? _error;
  TaskModel? _dismissedUpdate;

  /// What the last build showed, see [_derive].
  (bool, bool, bool)? _derived;
  bool _saving = false;
  bool _saved = false;

  AddTaskViewModelProvider get _provider =>
      addTaskViewModelProvider(widget.taskId);

  @override
  void initState() {
    super.initState();
    _fill(ref.read(_provider));
    for (final text in [_title, _description, _newStep]) {
      text.addListener(_onTyped);
    }
    _titleFocus.addListener(() => _onFocus(_titleFocus, _Field.title));
    _descriptionFocus.addListener(
      () => _onFocus(_descriptionFocus, _Field.description),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _newStep.dispose();
    _titleFocus.dispose();
    _descriptionFocus.dispose();
    _assigneeFocus.dispose();
    super.dispose();
  }

  void _fill(AddTaskUiState ui) {
    _title.text = ui.initialTitle;
    _description.text = ui.original?.description ?? '';
  }

  bool _hasChanges(AddTaskUiState ui) =>
      _newStep.text.trim().isNotEmpty ||
      ui.hasChanges(title: _title.text, description: _description.text);

  /// Whether the back gesture has to ask is decided before it starts, so this
  /// follows every keystroke. The counters and errors depend on the text, too.
  void _onTyped() {
    if (!mounted) return;
    if (_checked.isNotEmpty || _derive(ref.read(_provider)) != _derived) {
      setState(() {});
    }
  }

  bool get _titleNearLimit => _title.text.length > kTaskTitleMaxLength - 40;
  bool get _descriptionNearLimit =>
      _description.text.length > kTaskDescriptionMaxLength - 500;

  /// Everything else on screen that follows from the text.
  (bool, bool, bool) _derive(AddTaskUiState ui) =>
      (_hasChanges(ui), _titleNearLimit, _descriptionNearLimit);

  void _onFocus(FocusNode node, _Field field) {
    if (!node.hasFocus && mounted) setState(() => _checked.add(field));
  }

  /// Somebody else changed the task. A form in which nothing was touched simply
  /// shows the new version; otherwise the user's text stays, under a notice.
  void _onTaskChanged(AddTaskUiState? before, AddTaskUiState after) {
    if (before?.original == null && after.original != null) {
      _fill(after);
      return;
    }
    if (identical(before?.latest, after.latest) || _saving || _saved) return;
    if (after.changedElsewhere && !_hasChanges(after)) {
      ref.read(_provider.notifier).adoptLatest();
      _fill(ref.read(_provider));
    }
  }

  // ------------------------------------------------------------- validation

  String? _titleError(BuildContext context) {
    final title = _title.text.trim();
    if (title.isEmpty) return context.l10n.tfmTitleEmpty;
    if (title.length > kTaskTitleMaxLength) {
      return context.l10n.tfmTitleTooLong(kTaskTitleMaxLength);
    }
    return null;
  }

  String? _descriptionError(BuildContext context, AddTaskUiState ui) {
    final description = _description.text.trim();
    return description.length > kTaskDescriptionMaxLength &&
            description != ui.original?.description.trim()
        ? context.l10n.tfmDescriptionTooLong(kTaskDescriptionMaxLength)
        : null;
  }

  /// An edit may keep an assignee who is not on the list, such as a reviewer or
  /// somebody who has left.
  String? _assigneeError(
    BuildContext context,
    AddTaskUiState ui,
    WorkspaceContext workspace,
  ) {
    if (ui.original != null && !ui.assigneeChanged) return null;
    final uid = ui.assigneeId ?? defaultAssigneeOf(workspace);
    final possible =
        uid != _rejectedAssignee &&
        taskAssigneesFor(
          workspace,
          ui.latest,
        ).any((member) => member.uid == uid);
    return possible ? null : context.l10n.tfmAssigneeMissing;
  }

  bool _isInvalid(
    _Field field,
    AddTaskUiState ui,
    WorkspaceContext workspace,
  ) => switch (field) {
    _Field.title => _titleError(context) != null,
    _Field.description => _descriptionError(context, ui) != null,
    _Field.assignee => _assigneeError(context, ui, workspace) != null,
    _Field.checklist => validateChecklist(ui.checklist) != null,
  };

  /// Takes the user to [field]. Its error is a live region, which screen
  /// readers announce.
  void _goTo(_Field field) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (field) {
        case _Field.title:
          _titleFocus.requestFocus();
        case _Field.description:
          _descriptionFocus.requestFocus();
        case _Field.assignee:
          _assigneeFocus.descendants
              .where((node) => node.canRequestFocus && !node.skipTraversal)
              .firstOrNull
              ?.requestFocus();
        case _Field.checklist:
          _checklist.currentState?.focusFirstInvalid();
          // The step scrolls itself into view when it gets the focus; the
          // checklist as a whole may be taller than the screen.
          return;
      }
      final target = _keys[field]!.currentContext;
      if (target == null) return;
      unawaited(
        Scrollable.ensureVisible(
          target,
          alignment: 0.1,
          duration: AppMotion.resolve(context, AppMotion.base),
        ),
      );
    });
  }

  // ----------------------------------------------------------------- saving

  Future<void> _save(WorkspaceContext workspace) async {
    if (_saving || _saved) return;
    _checklist.currentState?.commitNewStep();
    final ui = ref.read(_provider);
    setState(() {
      _error = null;
      _checked.addAll(_Field.values);
    });
    final invalid = _Field.values
        .where((field) => _isInvalid(field, ui, workspace))
        .firstOrNull;
    if (invalid != null) {
      unawaited(AppHaptics.light());
      _goTo(invalid);
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = context.l10n;
    final isEdit = ui.original != null;
    setState(() => _saving = true);
    try {
      final id = await ref
          .read(_provider.notifier)
          .save(
            title: _title.text,
            description: _description.text,
            defaultAssigneeId: defaultAssigneeOf(workspace),
          );
      if (id == null || !mounted) return;
      _saved = true;
      unawaited(AppHaptics.medium());
      showTaskSaved(
        context,
        ref,
        message: isEdit ? l10n.taskUpdatedToast : l10n.taskCreatedToast,
        openTaskId: isEdit ? null : id,
      );
      _leave();
    } on MissingAssigneeException {
      if (!mounted) return;
      _rejectedAssignee = ui.assigneeId ?? defaultAssigneeOf(workspace);
      _goTo(_Field.assignee);
    } on InvalidChecklistException {
      // Valid here, so it is what a teammate added that makes it too long.
      if (mounted) _error = l10n.tfmStepLimit(ChecklistItem.maxItems);
    } on Object catch (e) {
      debugPrint('Saving a task failed: $e');
      if (!mounted) return;
      final what = isEdit
          ? l10n.taskUpdateErrorToast
          : l10n.taskCreateErrorToast;
      _error = '$what. ${describeAuthError(e, l10n).message}';
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _leave() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.tasks);

  Future<void> _confirmLeave() async {
    if (_saving) return;
    final l10n = context.l10n;
    final discard = await showTTConfirm(
      context,
      title: l10n.unsavedChangesTitle,
      message: l10n.tfmDiscardMessage,
      confirmLabel: l10n.tfmDiscard,
      cancelLabel: l10n.tfmKeepEditing,
      destructive: true,
    );
    if (discard && mounted) _leave();
  }

  // --------------------------------------------------------------- building

  @override
  Widget build(BuildContext context) {
    ref.listen(_provider, _onTaskChanged);
    final ui = ref.watch(_provider);
    final l10n = context.l10n;
    final loaded = _resolve(context, ui);
    final workspace = loaded.workspace;
    final compact = context.windowClass == WindowClass.compact;
    // Only a form on screen has something to lose.
    final dirty = workspace != null && _hasChanges(ui);
    _derived = _derive(ui);

    TTButton saveButton({required bool wide}) => TTButton(
      label: l10n.tfmSave,
      size: wide ? TTButtonSize.lg : TTButtonSize.md,
      expand: wide,
      loading: _saving,
      onPressed: () => unawaited(_save(workspace!)),
    );

    return PopScope(
      canPop: _saved || (!dirty && !_saving),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      child: Scaffold(
        appBar: TTTopBar.small(
          title: widget.taskId == null ? l10n.tfmNewTask : l10n.editTaskTitle,
          actions: [
            if (workspace != null && !compact)
              // The bar counts on the blank rim of an icon button.
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: TTTopBar.iconInset,
                ),
                child: saveButton(wide: false),
              ),
          ],
        ),
        body: workspace == null
            ? loaded.instead
            : _form(
                context,
                ui,
                workspace,
                compact ? saveButton(wide: true) : null,
              ),
      ),
    );
  }

  /// The workspace to work in, or what to show instead of the form.
  ({WorkspaceContext? workspace, Widget? instead}) _resolve(
    BuildContext context,
    AddTaskUiState ui,
  ) {
    final l10n = context.l10n;
    ({WorkspaceContext? workspace, Widget? instead}) instead(Widget widget) =>
        (workspace: null, instead: widget);
    TTEmptyState message(IconData icon, String title, String message) =>
        TTEmptyState(
          icon: icon,
          title: title,
          message: message,
          actionLabel: l10n.tfmGoBack,
          onAction: _leave,
        );

    final String workspaceId;
    if (widget.taskId case final taskId?) {
      void retry() => ref.invalidate(taskProvider(taskId));
      final task = ref.watch(taskProvider(taskId));
      if (task.hasValue && task.value == null && !_saving && !_saved) {
        return instead(
          message(AppIcons.tasks, l10n.routeMissingTask, l10n.tfmGoneMessage),
        );
      }
      final original = ui.original;
      if (original == null) {
        return instead(
          task.hasError && !task.isLoading
              ? TTErrorState(message: l10n.routeErrorTaskDetail, onRetry: retry)
              : TaskFormLoading(onRetry: retry),
        );
      }
      workspaceId = original.workspaceId;
    } else if (ui.workspaceId case final id?) {
      workspaceId = id;
    } else {
      void retry() => ref
        ..invalidate(workspaceIdsProvider)
        ..invalidate(workspacesProvider);
      switch (ref.watch(workspaceSelectionProvider)) {
        case WorkspaceSelected(:final workspace):
          workspaceId = workspace.id;
        case WorkspaceSelectionLoading():
          return instead(TaskFormLoading(onRetry: retry));
        case WorkspaceSelectionFailed():
          return instead(
            TTErrorState(message: l10n.tfmLoadError, onRetry: retry),
          );
        case NoWorkspace():
          return instead(
            message(
              AppIcons.workspace,
              l10n.tfmNoWorkspaceTitle,
              l10n.tfmNoWorkspaceMessage,
            ),
          );
      }
    }

    final async = ref.watch(workspaceContextProvider(workspaceId));
    final workspace = async.value;
    final latest = ui.latest;
    final allowed =
        workspace != null &&
        (latest == null
            ? workspace.me != null && workspace.permissions.tasks.add
            : workspace.permissionsFor(latest).canEdit);
    if (allowed) return (workspace: workspace, instead: null);
    if (workspace != null || async.error is NotAWorkspaceMember) {
      return instead(
        message(
          AppIcons.lock,
          latest == null ? l10n.tfmCannotAddTitle : l10n.tfmReadOnlyTitle,
          l10n.tfmReadOnlyMessage,
        ),
      );
    }
    void retry() => retryWorkspaceContext(ref, workspaceId);
    return instead(
      async.hasError && !async.isLoading
          ? TTErrorState(
              message: l10n.taskDetailMembersLoadError,
              onRetry: retry,
            )
          : TaskFormLoading(onRetry: retry),
    );
  }

  Widget _form(
    BuildContext context,
    AddTaskUiState ui,
    WorkspaceContext workspace,
    Widget? pinnedButton,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final showUpdate =
        ui.changedElsewhere &&
        !_saving &&
        !_saved &&
        ui.latest != _dismissedUpdate;
    final update = showUpdate
        ? TTBanner(
            message: l10n.tfmUpdatedElsewhere,
            onDismiss: () => setState(() => _dismissedUpdate = ui.latest),
          )
        : null;
    final error = _error == null
        ? null
        : TTBanner(message: _error!, tone: TTBannerTone.signal);
    // With the keyboard open, a pinned notice would take the room the field
    // needs.
    final tight =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        _tightHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!tight) ?update,
        if (pinnedButton == null) ?error,
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (tight) ?update,
                TTPage(
                  reading: true,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpace.x4,
                      bottom: AppSpace.x10,
                    ),
                    child: _fields(context, ui, workspace),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (pinnedButton != null) ...[
          ?error,
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.canvas,
              border: Border(top: BorderSide(color: colors.line)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppBreakpoints.margin(context),
                  vertical: AppSpace.x3,
                ),
                child: pinnedButton,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _fields(
    BuildContext context,
    AddTaskUiState ui,
    WorkspaceContext workspace,
  ) {
    final l10n = context.l10n;
    final vm = ref.read(_provider.notifier);
    final enabled = !_saving;
    final assignees = taskAssigneesFor(workspace, ui.latest);
    const gap = SizedBox(height: AppSpace.x5);
    final rule = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.x6),
      child: Divider(height: 1, thickness: 1, color: context.colors.line),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TTTextField(
          key: _keys[_Field.title],
          label: l10n.tfmTitleLabel,
          hint: l10n.tfmTitleHint,
          controller: _title,
          focusNode: _titleFocus,
          enabled: enabled,
          autofocus: widget.taskId == null,
          errorText: _checked.contains(_Field.title)
              ? _titleError(context)
              : null,
          // Wraps, but Enter goes on instead of breaking the line.
          keyboardType: TextInputType.text,
          inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          minLines: 1,
          maxLines: 4,
          maxLength: kTaskTitleMaxLength,
          showCounter: _titleNearLimit,
        ),
        gap,
        TTTextField(
          key: _keys[_Field.description],
          label: l10n.tfmDescriptionLabel,
          controller: _description,
          focusNode: _descriptionFocus,
          enabled: enabled,
          errorText: _checked.contains(_Field.description)
              ? _descriptionError(context, ui)
              : null,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          textCapitalization: TextCapitalization.sentences,
          minLines: 3,
          maxLines: null,
          maxLength: kTaskDescriptionMaxLength,
          showCounter: _descriptionNearLimit,
        ),
        rule,
        Focus(
          key: _keys[_Field.assignee],
          focusNode: _assigneeFocus,
          canRequestFocus: false,
          skipTraversal: true,
          child: TTSelect<String>(
            label: l10n.tfmAssigneeLabel,
            options: assigneeOptions(context, workspace, assignees),
            value:
                ui.assigneeId ??
                (ui.original == null ? defaultAssigneeOf(workspace) : null),
            placeholder: _absentAssignee(context, ui, workspace),
            helper: ui.latest?.taskStatus.isPendingReview ?? false
                ? l10n.tfmAssigneeReviewHelper
                : null,
            errorText: _checked.contains(_Field.assignee)
                ? _assigneeError(context, ui, workspace)
                : null,
            onChanged: enabled ? vm.setAssignee : null,
          ),
        ),
        gap,
        TTDateField(
          label: l10n.tfmDueLabel,
          value: ui.dueAt?.toLocal(),
          firstDate: ref.watch(nowProvider),
          clock: ref.watch(clockProvider),
          onChanged: enabled
              ? (day) =>
                    vm.setDueAt(dueAtForDay(day, current: ui.original?.dueAt))
              : null,
        ),
        gap,
        TTSelect<TaskPriority>(
          label: l10n.tfmPriorityLabel,
          options: priorityOptions(context),
          value: ui.type,
          onChanged: enabled ? vm.setType : null,
        ),
        rule,
        ChecklistEditor(
          key: _checklist,
          items: ui.checklist,
          newStep: _newStep,
          showErrors: _checked.contains(_Field.checklist),
          enabled: enabled,
          onChanged: vm.setChecklist,
        ),
      ],
    );
  }

  /// Names an assignee who is not among the options.
  String _absentAssignee(
    BuildContext context,
    AddTaskUiState ui,
    WorkspaceContext workspace,
  ) {
    final uid = ui.assigneeId;
    if (uid == null) return context.l10n.taskSelectMemberHint;
    final WorkspaceMemberModel? member = workspace.memberById(uid);
    return member == null
        ? context.l10n.taskDetailMemberUnavailable
        : memberName(context, member);
  }
}
