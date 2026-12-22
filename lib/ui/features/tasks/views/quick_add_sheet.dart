import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_date_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_rules.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_saver.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_seed.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/form/task_field_pickers.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/form/task_form_states.dart';

/// Lets the user add a task to [workspaceId], or to the selected workspace
/// when it is null. Completes when they are done, which includes the full form
/// when they went on to it.
Future<void> showQuickAddSheet(
  BuildContext context, {
  String? workspaceId,
}) async {
  final router = GoRouter.of(context);
  final openForm = await showTTSheet<bool>(
    context,
    title: context.l10n.tfmNewTask,
    padded: false,
    // The content scrolls itself, above buttons that stay in view.
    scrollable: false,
    builder: (_) => _QuickAdd(workspaceId: workspaceId),
  );
  if (openForm ?? false) await router.push<void>(AppRoutes.taskNew);
}

class _QuickAdd extends ConsumerStatefulWidget {
  const _QuickAdd({required this.workspaceId});

  final String? workspaceId;

  @override
  ConsumerState<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<_QuickAdd> {
  final _title = TextEditingController();
  final _titleFocus = FocusNode();

  /// Null until the user picks somebody.
  String? _assigneeId;
  DateTime? _dueAt;
  TaskPriority _priority = TaskPriority.normal;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  bool get _titleIsValid {
    final length = _title.text.trim().length;
    return length > 0 && length <= kTaskTitleMaxLength;
  }

  Future<void> _create(WorkspaceContext? workspace) async {
    if (_saving) return;
    if (workspace == null || !_titleIsValid) {
      // The Done key took the focus away.
      _titleFocus.requestFocus();
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final l10n = context.l10n;
    try {
      final id = await ref
          .read(taskFormSaverProvider)
          .create(
            workspaceId: workspace.workspace.id,
            title: _title.text,
            assigneeId: _assigneeId ?? defaultAssigneeOf(workspace),
            priority: _priority,
            dueAt: _dueAt,
          );
      unawaited(AppHaptics.medium());
      if (!mounted) {
        // Swiped away while saving; the task is there all the same.
        TTSnackbar.showGlobal(l10n.taskCreatedToast, tone: TTSnackTone.success);
        return;
      }
      showTaskSaved(
        context,
        ref,
        message: l10n.taskCreatedToast,
        openTaskId: id,
      );
      // Unless it is on its way out already: that would close the page below.
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Navigator.pop(context, false);
      }
    } on Object catch (e) {
      debugPrint('Creating a task failed: $e');
      final message = e is MissingAssigneeException
          ? l10n.tfmAssigneeMissing
          : '${l10n.taskCreateErrorToast}. '
                '${describeAuthError(e, l10n).message}';
      if (!mounted) {
        TTSnackbar.showGlobal(message, tone: TTSnackTone.error);
        return;
      }
      setState(() {
        _saving = false;
        _error = message;
      });
      _titleFocus.requestFocus();
    }
  }

  void _openForm(String workspaceId) {
    ref
        .read(taskFormSeedProvider)
        .put(
          TaskFormSeed(
            workspaceId: workspaceId,
            title: _title.text,
            priority: _priority,
            assigneeId: _assigneeId,
            dueAt: _dueAt,
          ),
        );
    Navigator.pop(context, true);
  }

  /// Runs a picker and gives the keyboard back to the title.
  Future<void> _pick(Future<void> Function() picker) async {
    await picker();
    if (mounted) _titleFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selection = widget.workspaceId == null
        ? ref.watch(workspaceSelectionProvider)
        : null;
    final workspaceId =
        widget.workspaceId ??
        (selection is WorkspaceSelected ? selection.workspace.id : null);

    if (selection is NoWorkspace) {
      return _message(
        AppIcons.workspace,
        l10n.tfmNoWorkspaceTitle,
        l10n.tfmNoWorkspaceMessage,
      );
    }
    final async = workspaceId == null
        ? null
        : ref.watch(workspaceContextProvider(workspaceId));
    final workspace = async?.value;
    if (workspace == null) {
      if (async?.error is NotAWorkspaceMember) return _notAllowed(context);
      final failed = async == null
          ? selection is WorkspaceSelectionFailed
          : async.hasError && !async.isLoading;
      if (failed) {
        return SingleChildScrollView(
          child: TTErrorState(
            message: l10n.tfmLoadError,
            fill: false,
            onRetry: () {
              if (workspaceId != null) {
                retryWorkspaceContext(ref, workspaceId);
              } else {
                ref
                  ..invalidate(workspaceIdsProvider)
                  ..invalidate(workspacesProvider);
              }
            },
          ),
        );
      }
    } else if (workspace.me == null || !workspace.permissions.tasks.add) {
      return _notAllowed(context);
    }
    // While the workspace loads the title can already be typed.
    return _form(context, workspace);
  }

  Widget _notAllowed(BuildContext context) => _message(
    AppIcons.lock,
    context.l10n.tfmCannotAddTitle,
    context.l10n.tfmReadOnlyMessage,
  );

  Widget _message(IconData icon, String title, String message) =>
      SingleChildScrollView(
        child: TTEmptyState(
          icon: icon,
          title: title,
          message: message,
          fill: false,
          actionLabel: context.l10n.closeLabel,
          onAction: () => Navigator.pop(context),
        ),
      );

  Widget _form(BuildContext context, WorkspaceContext? workspace) {
    final l10n = context.l10n;
    final margin = AppBreakpoints.margin(context);
    final titleLength = _title.text.trim().length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: TTTextField(
                    label: l10n.tfmTitleLabel,
                    hint: l10n.tfmTitleHint,
                    controller: _title,
                    focusNode: _titleFocus,
                    autofocus: true,
                    readOnly: _saving,
                    // Wraps, but Done creates instead of breaking the line.
                    keyboardType: TextInputType.text,
                    inputFormatters: [
                      FilteringTextInputFormatter.singleLineFormatter,
                    ],
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: kTaskTitleMaxLength,
                    showCounter: titleLength > kTaskTitleMaxLength - 40,
                    errorText: titleLength > kTaskTitleMaxLength
                        ? l10n.tfmTitleTooLong(kTaskTitleMaxLength)
                        : null,
                    onSubmitted: (_) => unawaited(_create(workspace)),
                  ),
                ),
                const SizedBox(height: AppSpace.x3),
                TTChipRow(children: _chips(context, workspace)),
                if (_error case final error?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpace.x2),
                    child: TTBanner(message: error, tone: TTBannerTone.signal),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.x3),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          child: Wrap(
            spacing: AppSpace.x2,
            children: [
              TTButton(
                label: l10n.tfmCreate,
                loading: _saving,
                onPressed: workspace != null && _titleIsValid
                    ? () => unawaited(_create(workspace))
                    : null,
              ),
              TTButton(
                label: l10n.tfmMoreOptions,
                variant: TTButtonVariant.ghost,
                onPressed: workspace == null || _saving
                    ? null
                    : () => _openForm(workspace.workspace.id),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _chips(BuildContext context, WorkspaceContext? workspace) {
    final l10n = context.l10n;
    final now = ref.watch(nowProvider);
    final uid = workspace == null
        ? null
        : _assigneeId ?? defaultAssigneeOf(workspace);
    final assignee = workspace?.memberById(uid);

    return [
      TaskValueChip(
        field: l10n.tfmAssigneeLabel,
        value: assignee == null
            ? l10n.tfmAssigneeLabel
            : uid == workspace!.uid
            ? l10n.tfmMe
            : memberName(context, assignee),
        leading: const Icon(AppIcons.user, size: AppIconSizes.sm),
        onTap: workspace == null || _saving
            ? null
            : (chip) => unawaited(
                _pick(() async {
                  final picked = await showOptionPicker<String>(
                    chip,
                    title: l10n.tfmAssigneeLabel,
                    options: assigneeOptions(
                      chip,
                      workspace,
                      taskAssigneesFor(workspace, null),
                    ),
                    value: uid,
                  );
                  if (picked != null && mounted) {
                    setState(() => _assigneeId = picked);
                  }
                }),
              ),
      ),
      TaskValueChip(
        field: l10n.tfmDueLabel,
        value: dueLabel(context, _dueAt, now),
        leading: const Icon(AppIcons.calendar, size: AppIconSizes.sm),
        onTap: _saving
            ? null
            : (chip) => unawaited(
                _pick(() async {
                  final picked = await showTTDateChoices(
                    chip,
                    title: l10n.tfmDueLabel,
                    value: _dueAt?.toLocal(),
                    firstDate: now,
                    clock: () => now,
                  );
                  if (picked != null && mounted) {
                    setState(() => _dueAt = dueAtForDay(picked.date));
                  }
                }),
              ),
      ),
      TaskValueChip(
        field: l10n.tfmPriorityLabel,
        value: _priority.localizedLabel(l10n),
        leading: PriorityMark(priority: _priority),
        onTap: _saving
            ? null
            : (chip) => unawaited(
                _pick(() async {
                  final picked = await showOptionPicker<TaskPriority>(
                    chip,
                    title: l10n.tfmPriorityLabel,
                    options: priorityOptions(chip),
                    value: _priority,
                  );
                  if (picked != null && mounted) {
                    setState(() => _priority = picked);
                  }
                }),
              ),
      ),
    ];
  }
}
