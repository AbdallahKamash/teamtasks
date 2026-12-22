import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/unsaved_changes_guard.dart';
import 'package:teamtasks/ui/features/workspace/view_models/add_workspace_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/workspace_color_picker.dart';

class AddWorkspaceScreen extends ConsumerStatefulWidget {
  const AddWorkspaceScreen({super.key});

  @override
  ConsumerState<AddWorkspaceScreen> createState() => _AddWorkspaceScreenState();
}

class _AddWorkspaceScreenState extends ConsumerState<AddWorkspaceScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _nameFocus = FocusNode();
  final _descriptionFocus = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uiState = ref.watch(addWorkspaceViewModelProvider);
    final vm = ref.read(addWorkspaceViewModelProvider.notifier);
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return UnsavedChangesGuard(
      hasUnsavedChanges: uiState.dirty,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.addWorkspaceTitle),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.workspaceDetailsHeading,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _descriptionFocus.requestFocus(),
                      enabled: !uiState.isSubmitting,
                      onChanged: (_) => vm.markDirty(),
                      decoration: InputDecoration(
                        labelText: l10n.workspaceNameLabel,
                        hintText: l10n.workspaceNameHint,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _descriptionController,
                      focusNode: _descriptionFocus,
                      enabled: !uiState.isSubmitting,
                      maxLines: 3,
                      maxLength: 250,
                      onChanged: (_) => vm.markDirty(),
                      decoration: InputDecoration(
                        labelText: l10n.workspaceDescriptionLabel,
                        hintText: l10n.workspaceDescriptionHint,
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.workspaceColorLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    WorkspaceColorPicker(
                      selectedColor: uiState.selectedColor,
                      enabled: !uiState.isSubmitting,
                      onColorSelected: vm.setColor,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: l10n.createButton,
                      isLoading: uiState.isSubmitting,
                      onPressed: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        final result = await vm.submit(
                          name: _nameController.text,
                          description: _descriptionController.text,
                        );
                        showFeedbackToast(result.feedback);
                        if (result.ok) {
                          unawaited(AppHaptics.medium());
                          if (context.mounted) {
                            _nameController.clear();
                            _descriptionController.clear();
                            ref.read(routerProvider).pop();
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
    );
  }
}
