import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/models/user_model.dart';
import 'package:teamtasks/router/router.dart';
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
    Future.microtask(() {
      if (mounted) vm.initFromUser(user);
    });
  }

  Future<void> _pickDob(EditProfileUiState uiState, EditProfileViewModel vm) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: uiState.selectedDob ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      AppHaptics.selection();
      vm.setDob(picked);
    }
  }

  Future<void> _submitSave(EditProfileViewModel vm) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final ok = await vm.save(
      displayName: _displayNameController.text,
      pfpUrl: _pfpController.text,
    );
    if (ok) {
      AppHaptics.medium();
      if (mounted) {
        ref.read(routerProvider).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
          title: const Text('تعديل الملف الشخصي'),
        ),
        body: SafeArea(
          child: userAsync.when(
            data: (user) {
              if (user == null) {
                return const Center(
                  child: Text('تعذّر العثور على بيانات الحساب.'),
                );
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
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                          'المعلومات الشخصية',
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
                          decoration: const InputDecoration(
                            labelText: 'الاسم بالكامل',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _pfpController,
                          focusNode: _pfpFocus,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (!uiState.isSaving) _submitSave(vm);
                          },
                          enabled: !uiState.isSaving,
                          keyboardType: TextInputType.url,
                          onChanged: vm.onPfpChanged,
                          decoration: const InputDecoration(
                            labelText: 'رابط الصورة الشخصية',
                            hintText: 'اتركه فارغاً لحذف الصورة',
                            prefixIcon: Icon(Icons.image_outlined),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'تاريخ الميلاد',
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
                                    tooltip: 'مسح التاريخ',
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
                                    : 'اختر تاريخ الميلاد',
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
                          label: 'حفظ التغييرات',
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
                    'تعذّر تحميل بيانات الحساب.',
                    style: TextStyle(color: semantic.danger),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton.icon(
                    onPressed: () => ref.invalidate(currentUserDataProvider),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('إعادة المحاولة'),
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
