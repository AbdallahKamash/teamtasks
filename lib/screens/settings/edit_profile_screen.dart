import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/user_model.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/core/widgets/unsaved_changes_guard.dart';
import 'package:teamtasks/ui/features/settings/view_models/edit_profile_view_model.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _displayNameController = TextEditingController();
  final _pfpController = TextEditingController();
  final _displayNameFocus = FocusNode();
  final _pfpFocus = FocusNode();
  bool _seeded = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    _pfpController.dispose();
    _displayNameFocus.dispose();
    _pfpFocus.dispose();
    super.dispose();
  }

  void _seedOnce(UserModel user, EditProfileViewModel vm) {
    if (_seeded) return;
    _seeded = true;
    _displayNameController.text = user.displayName;
    _pfpController.text = user.pfp ?? '';
    unawaited(
      Future.microtask(() {
        if (mounted) vm.initFromUser(user);
      }),
    );
  }

  Future<void> _pickDob(
    EditProfileUiState uiState,
    EditProfileViewModel vm,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: uiState.selectedDob ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      unawaited(AppHaptics.selection());
      vm.setDob(picked);
    }
  }

  Future<void> _submitSave(EditProfileViewModel vm) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await vm.save(
      displayName: _displayNameController.text,
      pfpUrl: _pfpController.text,
    );
    showFeedbackToast(result.feedback);
    if (result.ok) {
      unawaited(AppHaptics.medium());
      if (mounted) {
        ref.read(routerProvider).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final userAsync = ref.watch(currentUserDataProvider);
    final uiState = ref.watch(editProfileViewModelProvider);
    final vm = ref.read(editProfileViewModelProvider.notifier);
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return UnsavedChangesGuard(
      hasUnsavedChanges: uiState.dirty,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.editProfileTitle),
        ),
        body: SafeArea(
          child: userAsync.when(
            data: (user) {
              if (user == null) {
                return Center(child: Text(l10n.accountNotFoundMessage));
              }
              _seedOnce(user, vm);

              final effectivePreviewName = uiState.initialized
                  ? uiState.displayNamePreview
                  : user.displayName;
              final effectivePreviewPfp = uiState.initialized
                  ? uiState.pfpPreviewUrl
                  : (user.pfp ?? '');
              final effectiveDob = uiState.initialized
                  ? uiState.selectedDob
                  : user.dob;

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: AppAvatar(
                            name: effectivePreviewName.trim().isEmpty
                                ? user.displayName
                                : effectivePreviewName,
                            imageUrl: effectivePreviewPfp,
                            radius: 44,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.personalInfoHeading,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _displayNameController,
                          focusNode: _displayNameFocus,
                          textInputAction: TextInputAction.next,
                          onSubmitted: (_) => _pfpFocus.requestFocus(),
                          enabled: !uiState.isSaving,
                          onChanged: vm.onDisplayNameChanged,
                          decoration: InputDecoration(
                            labelText: l10n.profileFullNameLabel,
                            prefixIcon: const Icon(
                              Icons.person_outline_rounded,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _pfpController,
                          focusNode: _pfpFocus,
                          textDirection: TextDirection.ltr,
                          textAlign: context.isRtl
                              ? TextAlign.right
                              : TextAlign.left,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (!uiState.isSaving) unawaited(_submitSave(vm));
                          },
                          enabled: !uiState.isSaving,
                          keyboardType: TextInputType.url,
                          onChanged: vm.onPfpChanged,
                          decoration: InputDecoration(
                            labelText: l10n.profileAvatarUrlLabel,
                            hintText: l10n.profileAvatarUrlHint,
                            prefixIcon: const Icon(Icons.image_outlined),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.profileDobLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: semantic.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        InputDecorator(
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xxs,
                            ),
                            prefixIcon: const Icon(
                              Icons.calendar_today_outlined,
                            ),
                            suffixIcon: effectiveDob != null
                                ? IconButton(
                                    tooltip: l10n.profileClearDobTooltip,
                                    onPressed: uiState.isSaving
                                        ? null
                                        : vm.clearSelectedDob,
                                    icon: const Icon(Icons.clear_rounded),
                                  )
                                : null,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            onTap: uiState.isSaving
                                ? null
                                : () => _pickDob(uiState, vm),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.sm,
                              ),
                              child: Text(
                                effectiveDob != null
                                    ? DisplayFormatters.formatDate(effectiveDob)
                                    : l10n.profileSelectDob,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: effectiveDob == null
                                      ? semantic.textMuted
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppPrimaryButton(
                          label: l10n.saveChanges,
                          isLoading: uiState.isSaving,
                          onPressed: () => _submitSave(vm),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            loading: () => const FormDetailSkeleton(),
            error: (_, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.settingsLoadError,
                    style: TextStyle(color: semantic.danger),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton.icon(
                    onPressed: () => ref.invalidate(currentUserDataProvider),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(l10n.retryLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
