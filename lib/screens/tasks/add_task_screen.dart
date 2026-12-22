import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/unsaved_changes_guard.dart';
import 'package:teamtasks/ui/features/tasks/view_models/add_task_view_model.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  const AddTaskScreen({super.key, this.task});

  final TaskModel? task;

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController = TextEditingController(
    text: widget.task?.title ?? '',
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.task?.description ?? '');
  final _titleFocus = FocusNode();
  final _descriptionFocus = FocusNode();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _titleFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = addTaskViewModelProvider(widget.task?.id);
    final ui = ref.watch(provider);
    final vm = ref.read(provider.notifier);

    final workspaceId =
        widget.task?.workspaceId ?? ref.watch(selectedWorkspaceProvider)?.id;
    final contextAsync = workspaceId == null
        ? const AsyncLoading<WorkspaceContext>()
        : ref.watch(workspaceContextProvider(workspaceId));
    final eligibleAssignees = switch (contextAsync.value) {
      final workspaceContext? => AddTaskViewModel.assigneesFor(
        workspaceContext,
        widget.task,
      ),
      null => const <WorkspaceMemberModel>[],
    };

    // Guard against DropdownButton assertion when editing a task whose
    // current assignee is no longer in eligibleAssignees.
    final safeAssigneeValue =
        eligibleAssignees.any((m) => m.uid == ui.assigneeId)
        ? ui.assigneeId
        : null;

    final l10n = context.l10n;
    final isEditing = widget.task != null;

    return UnsavedChangesGuard(
      hasUnsavedChanges: ui.dirty && !ui.isSubmitting,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? l10n.editTaskTitle : l10n.addTaskTitle),
          leading: AppBackButton(
            onPressed: () async {
              if (ui.dirty && !ui.isSubmitting) {
                final discard = await UnsavedChangesGuard.confirmDiscard(
                  context,
                );
                if (!discard || !context.mounted) return;
              }
              if (context.mounted) context.pop();
            },
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.taskSectionDetails,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _titleController,
                        focusNode: _titleFocus,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _descriptionFocus.requestFocus(),
                        onChanged: (_) => vm.markDirty(),
                        decoration: InputDecoration(
                          labelText: l10n.taskTitleLabel,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.taskTitleRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _descriptionController,
                        focusNode: _descriptionFocus,
                        onChanged: (_) => vm.markDirty(),
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: l10n.taskDescriptionLabel,
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l10n.taskSectionSettings,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<TaskPriority>(
                        initialValue: ui.type,
                        decoration: InputDecoration(
                          labelText: l10n.taskTypeLabel,
                        ),
                        items: [
                          for (final p in TaskPriority.values)
                            DropdownMenuItem(
                              value: p,
                              child: Text(p.localizedLabel(l10n)),
                            ),
                        ],
                        onChanged: ui.isSubmitting ? null : vm.setType,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (workspaceId != null)
                        contextAsync.when(
                          data: (loaded) => DropdownButtonFormField<String>(
                            initialValue: safeAssigneeValue,
                            decoration: InputDecoration(
                              labelText: l10n.taskAssignToLabel,
                            ),
                            items: [
                              for (final m in eligibleAssignees)
                                DropdownMenuItem(
                                  value: m.uid,
                                  child: Text(
                                    m.uid == loaded.uid
                                        ? l10n.taskAssigneeSelfSuffix(
                                            m.displayName,
                                          )
                                        : m.displayName,
                                  ),
                                ),
                            ],
                            onChanged:
                                eligibleAssignees.isEmpty || ui.isSubmitting
                                ? null
                                : vm.setAssignee,
                            hint: Text(
                              eligibleAssignees.isEmpty
                                  ? l10n.taskNoEligibleMembers
                                  : l10n.taskSelectMemberHint,
                            ),
                            validator: (val) {
                              // An edit may leave the assignee alone.
                              if (!isEditing &&
                                  eligibleAssignees.isNotEmpty &&
                                  val == null) {
                                return l10n.taskSelectMemberRequired;
                              }
                              return null;
                            },
                          ),
                          loading: () => const LinearProgressIndicator(),
                          error: (_, _) => Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.taskDetailMembersLoadError,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  ref.invalidate(
                                    workspaceMembersProvider(workspaceId),
                                  );
                                  ref.invalidate(
                                    rolePermissionsProvider(workspaceId),
                                  );
                                },
                                child: Text(l10n.retryLabel),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      AppPrimaryButton(
                        label: isEditing
                            ? l10n.taskSaveChangesButton
                            : l10n.taskSaveButton,
                        isLoading: ui.isSubmitting,
                        // Without a loaded member list the assignee can't be
                        // validated, so saving would create an unassigned task.
                        onPressed: !contextAsync.hasValue || ui.isLoading
                            ? null
                            : () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                if (!_formKey.currentState!.validate()) {
                                  unawaited(AppHaptics.light());
                                  return;
                                }
                                final ok = await vm.submit(
                                  title: _titleController.text,
                                  description: _descriptionController.text,
                                );
                                if (ok) {
                                  unawaited(AppHaptics.medium());
                                  if (context.mounted) {
                                    context.pop();
                                  }
                                }
                              },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
