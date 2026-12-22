import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/screens/workspace/delete_confirmation_dialog.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/unsaved_changes_guard.dart';
import 'package:teamtasks/ui/features/workspace/view_models/edit_workspace_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/workspace_color_picker.dart';

class EditWorkspaceScreen extends ConsumerStatefulWidget {
  const EditWorkspaceScreen({required this.workspace, super.key});

  final WorkspaceModel workspace;

  @override
  ConsumerState<EditWorkspaceScreen> createState() =>
      _EditWorkspaceScreenState();
}

class _EditWorkspaceScreenState extends ConsumerState<EditWorkspaceScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _logoUrlController;
  final _nameFocus = FocusNode();
  final _descriptionFocus = FocusNode();
  final _logoUrlFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.workspace.name);
    _descriptionController = TextEditingController(
      text: widget.workspace.description ?? '',
    );
    _logoUrlController = TextEditingController(
      text: widget.workspace.logoUrl ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _logoUrlController.dispose();
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    _logoUrlFocus.dispose();
    super.dispose();
  }

  Future<void> _submitSave(EditWorkspaceViewModel vm) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await vm.save(
      name: _nameController.text,
      description: _descriptionController.text,
      logoUrl: _logoUrlController.text,
    );
    showFeedbackToast(result.feedback);
    if (result.ok) {
      unawaited(AppHaptics.medium());
      if (mounted) {
        ref.read(routerProvider).pop();
      }
    }
  }

  Future<void> _confirmDelete(EditWorkspaceViewModel vm) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (_) =>
          DeleteConfirmationDialog(workspaceName: widget.workspace.name),
    );
    if (confirmed != true || !mounted) return;

    final deleted = await vm.deleteWorkspace();
    showFeedbackToast(deleted.feedback);
    if (!deleted.ok || !mounted) return;
    unawaited(AppHaptics.medium());
    final router = ref.read(routerProvider);
    router.canPop() ? router.pop() : router.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(editWorkspaceViewModelProvider(widget.workspace));
    final vm = ref.read(
      editWorkspaceViewModelProvider(widget.workspace).notifier,
    );
    final canDelete = ref.watch(
      currentUserPermissionsProvider.select(
        (p) => p.value?.workspace.delete ?? false,
      ),
    );
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return UnsavedChangesGuard(
      hasUnsavedChanges: uiState.dirty,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.editWorkspaceTitle),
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
                    Center(
                      child: AppAvatar(
                        name: uiState.previewName.trim().isEmpty
                            ? widget.workspace.name
                            : uiState.previewName,
                        imageUrl: uiState.logoPreviewUrl,
                        radius: 44,
                        backgroundColor: uiState.selectedColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      controller: _nameController,
                      focusNode: _nameFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => _descriptionFocus.requestFocus(),
                      enabled: !uiState.isBusy,
                      onChanged: vm.updateNamePreview,
                      decoration: InputDecoration(
                        labelText: l10n.workspaceNameLabel,
                        hintText: l10n.workspaceNameHint,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _descriptionController,
                      focusNode: _descriptionFocus,
                      enabled: !uiState.isBusy,
                      maxLines: 3,
                      maxLength: 250,
                      onChanged: (_) => vm.markDirty(),
                      decoration: InputDecoration(
                        labelText: l10n.workspaceDescriptionLabel,
                        hintText: l10n.workspaceDescriptionShortHint,
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _logoUrlController,
                      focusNode: _logoUrlFocus,
                      textDirection: TextDirection.ltr,
                      textAlign: context.isRtl
                          ? TextAlign.right
                          : TextAlign.left,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (!uiState.isBusy) unawaited(_submitSave(vm));
                      },
                      enabled: !uiState.isBusy,
                      keyboardType: TextInputType.url,
                      onChanged: vm.updateLogoPreview,
                      decoration: InputDecoration(
                        labelText: l10n.workspaceLogoUrlLabel,
                        hintText: 'https://example.com/logo.png',
                        hintTextDirection: TextDirection.ltr,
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
                      enabled: !uiState.isBusy,
                      onColorSelected: vm.setColor,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: l10n.saveChanges,
                      isLoading: uiState.isBusy,
                      onPressed: () => _submitSave(vm),
                    ),
                    if (canDelete) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppDangerButton(
                        label: l10n.deleteWorkspaceButton,
                        icon: Icons.delete_forever_rounded,
                        isLoading: uiState.isBusy,
                        onPressed: () => _confirmDelete(vm),
                      ),
                    ],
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
