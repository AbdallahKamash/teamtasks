import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/workspace/delete_confirmation_dialog.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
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
    super.dispose();
  }

  Future<void> _confirmDelete(EditWorkspaceViewModel vm) async {
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (_) =>
          DeleteConfirmationDialog(workspaceName: widget.workspace.name),
    );
    if (confirmed != true || !mounted) return;

    final deleted = await vm.deleteWorkspace();
    if (!deleted || !mounted) return;
    final router = ref.read(routerProvider);
    router.canPop() ? router.pop() : router.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(
      editWorkspaceViewModelProvider(widget.workspace),
    );
    final vm = ref.read(
      editWorkspaceViewModelProvider(widget.workspace).notifier,
    );
    final canDelete = ref.watch(
      currentUserPermissionsProvider.select(
        (p) => p.value?.workspace.delete ?? false,
      ),
    );
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return UnsavedChangesGuard(
      hasUnsavedChanges: uiState.dirty,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Text('تعديل مساحة العمل'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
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
                      enabled: !uiState.isBusy,
                      onChanged: vm.updateNamePreview,
                      decoration: const InputDecoration(
                        labelText: 'اسم مساحة العمل',
                        hintText: 'مثلاً: مشروعي الجديد',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _descriptionController,
                      enabled: !uiState.isBusy,
                      maxLines: 3,
                      maxLength: 250,
                      onChanged: (_) => vm.markDirty(),
                      decoration: const InputDecoration(
                        labelText: 'وصف مساحة العمل (اختياري)',
                        hintText: 'وصف قصير...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _logoUrlController,
                      enabled: !uiState.isBusy,
                      keyboardType: TextInputType.url,
                      onChanged: vm.updateLogoPreview,
                      decoration: const InputDecoration(
                        labelText: 'رابط الشعار (اختياري)',
                        hintText: 'https://example.com/logo.png',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'لون مساحة العمل',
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
                      label: 'حفظ التغييرات',
                      isLoading: uiState.isBusy,
                      onPressed: () async {
                        final ok = await vm.save(
                          name: _nameController.text,
                          description: _descriptionController.text,
                          logoUrl: _logoUrlController.text,
                        );
                        if (ok && context.mounted) {
                          ref.read(routerProvider).pop();
                        }
                      },
                    ),
                    if (canDelete) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppDangerButton(
                        label: 'حذف مساحة العمل',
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
