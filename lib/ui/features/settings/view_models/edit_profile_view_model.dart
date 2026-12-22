import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'edit_profile_view_model.g.dart';

@immutable
class EditProfileUiState {
  const EditProfileUiState({
    this.selectedDob,
    this.clearDob = false,
    this.pfpPreviewUrl = '',
    this.displayNamePreview = '',
    this.initialized = false,
    this.isSaving = false,
    this.dirty = false,
    this.saved,
  });

  final DateTime? selectedDob;
  final bool clearDob;
  final String pfpPreviewUrl;
  final String displayNamePreview;
  final bool initialized;
  final bool isSaving;
  final bool dirty;

  /// The profile the form was filled from.
  final UserModel? saved;

  /// Whether the form differs from [saved]: typing a letter and deleting it
  /// again leaves nothing to save.
  bool get hasChanges {
    final saved = this.saved;
    return saved != null &&
        (displayNamePreview.trim() != saved.displayName.trim() ||
            pfpPreviewUrl.trim() != (saved.pfp ?? '').trim() ||
            selectedDob != saved.dob);
  }

  EditProfileUiState copyWith({
    DateTime? selectedDob,
    bool nullifyDob = false,
    bool? clearDob,
    String? pfpPreviewUrl,
    String? displayNamePreview,
    bool? initialized,
    bool? isSaving,
    bool? dirty,
    UserModel? saved,
  }) {
    return EditProfileUiState(
      selectedDob: nullifyDob ? null : (selectedDob ?? this.selectedDob),
      clearDob: clearDob ?? this.clearDob,
      pfpPreviewUrl: pfpPreviewUrl ?? this.pfpPreviewUrl,
      displayNamePreview: displayNamePreview ?? this.displayNamePreview,
      initialized: initialized ?? this.initialized,
      isSaving: isSaving ?? this.isSaving,
      dirty: dirty ?? this.dirty,
      saved: saved ?? this.saved,
    );
  }
}

@riverpod
class EditProfileViewModel extends _$EditProfileViewModel {
  @override
  EditProfileUiState build() => const EditProfileUiState();

  /// The longest name and picture address the security rules accept.
  static const int maxNameLength = 80;
  static const int maxPictureLength = 2048;

  static String? validateName(String? value, AppLocalizations l10n) =>
      ValidationService.validateDisplayName(value, l10n) ??
      _tooLong(value, maxNameLength, l10n);

  static String? validatePicture(String? value, AppLocalizations l10n) =>
      ValidationService.validateOptionalHttpUrl(value, l10n) ??
      _tooLong(value, maxPictureLength, l10n);

  static String? _tooLong(String? value, int max, AppLocalizations l10n) =>
      (value?.trim().length ?? 0) > max ? l10n.stgTooLong(max) : null;

  /// Seeds profile form fields once so subsequent stream emissions never
  /// overwrite edits the user has already made.
  void initFromUser(UserModel user) {
    if (state.initialized) return;
    state = EditProfileUiState(
      selectedDob: user.dob,
      pfpPreviewUrl: user.pfp ?? '',
      displayNamePreview: user.displayName,
      initialized: true,
      saved: user,
    );
  }

  void onDisplayNameChanged(String value) {
    state = state.copyWith(displayNamePreview: value, dirty: true);
  }

  void onPfpChanged(String value) {
    state = state.copyWith(pfpPreviewUrl: value, dirty: true);
  }

  void setDob(DateTime dob) {
    state = state.copyWith(selectedDob: dob, clearDob: false, dirty: true);
  }

  void clearSelectedDob() {
    state = state.copyWith(nullifyDob: true, clearDob: true, dirty: true);
  }

  Future<ActionResult> save({
    required String displayName,
    required String pfpUrl,
  }) async {
    if (state.isSaving) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);

    final nameError = validateName(displayName, l10n);
    if (nameError != null) {
      return ActionResult.failure(
        ActionFeedback(FeedbackTone.warning, l10n.invalidDataTitle, nameError),
      );
    }

    final urlError = validatePicture(pfpUrl, l10n);
    if (urlError != null) {
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.warning,
          l10n.invalidUrlToastTitle,
          urlError,
        ),
      );
    }

    state = state.copyWith(isSaving: true);
    try {
      await ref
          .read(authRepositoryProvider)
          .updateUserMetadata(
            displayName: displayName.trim(),
            pfp: pfpUrl.trim(),
            dob: state.clearDob ? null : state.selectedDob,
            clearDob: state.clearDob,
          );
      if (ref.mounted) {
        state = state.copyWith(
          isSaving: false,
          dirty: false,
          saved: state.saved?.copyWith(
            displayName: displayName.trim(),
            pfp: pfpUrl.trim(),
            dob: state.selectedDob,
          ),
        );
      }
      return ActionResult.success(
        feedback: ActionFeedback(
          FeedbackTone.success,
          l10n.profileUpdatedToast,
        ),
      );
    } catch (e) {
      debugPrint('updateProfile error: $e');
      if (ref.mounted) state = state.copyWith(isSaving: false);
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          l10n.profileUpdateErrorToast,
          describeAuthError(e, l10n).message,
        ),
      );
    }
  }
}
