import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'edit_workspace_view_model.g.dart';

@immutable
class EditWorkspaceUiState {
  const EditWorkspaceUiState({
    required this.selectedColor,
    required this.previewName,
    this.logoPreviewUrl = '',
    this.isBusy = false,
    this.dirty = false,
  });

  final Color selectedColor;
  final String previewName;
  final String logoPreviewUrl;
  final bool isBusy;
  final bool dirty;

  EditWorkspaceUiState copyWith({
    Color? selectedColor,
    String? previewName,
    String? logoPreviewUrl,
    bool? isBusy,
    bool? dirty,
  }) {
    return EditWorkspaceUiState(
      selectedColor: selectedColor ?? this.selectedColor,
      previewName: previewName ?? this.previewName,
      logoPreviewUrl: logoPreviewUrl ?? this.logoPreviewUrl,
      isBusy: isBusy ?? this.isBusy,
      dirty: dirty ?? this.dirty,
    );
  }
}

@riverpod
class EditWorkspaceViewModel extends _$EditWorkspaceViewModel {
  @override
  EditWorkspaceUiState build(WorkspaceModel workspace) {
    return EditWorkspaceUiState(
      selectedColor: ColorUtils.parseHexColor(workspace.color),
      previewName: workspace.name,
      logoPreviewUrl: workspace.logoUrl ?? '',
    );
  }

  void setColor(Color color) {
    state = state.copyWith(selectedColor: color, dirty: true);
  }

  void updateNamePreview(String name) {
    state = state.copyWith(previewName: name, dirty: true);
  }

  void updateLogoPreview(String logoUrl) {
    state = state.copyWith(logoPreviewUrl: logoUrl, dirty: true);
  }

  void markDirty() {
    if (!state.dirty) state = state.copyWith(dirty: true);
  }

  Future<ActionResult> save({
    required String name,
    required String description,
    required String logoUrl,
  }) async {
    if (state.isBusy) return const ActionResult.ignored();

    final l10n = ref.read(appLocalizationsProvider);
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.warning,
          l10n.authRequiredFieldTitle,
          l10n.workspaceNameRequiredMessage,
        ),
      );
    }

    final urlError = ValidationService.validateOptionalHttpUrl(logoUrl, l10n);
    if (urlError != null) {
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.warning,
          l10n.invalidUrlToastTitle,
          urlError,
        ),
      );
    }

    state = state.copyWith(isBusy: true);
    try {
      final trimmedDesc = description.trim();
      final trimmedLogo = logoUrl.trim();
      final updated = workspace.copyWith(
        name: trimmedName,
        color: ColorUtils.colorToHex(state.selectedColor),
        description: trimmedDesc.isEmpty ? null : trimmedDesc,
        logoUrl: trimmedLogo.isEmpty ? null : trimmedLogo,
      );

      await ref.read(workspaceRepositoryProvider).updateWorkspace(updated);
      // The list is live; only this one-off read needs a refresh. Without the
      // check, leaving the screen early would turn the save into a failure.
      if (ref.mounted) {
        ref.invalidate(workspaceByIdProvider(workspace.id));
        state = state.copyWith(isBusy: false, dirty: false);
      }
      return ActionResult.success(
        feedback: ActionFeedback(
          FeedbackTone.success,
          l10n.workspaceUpdatedToast,
        ),
      );
    } catch (e) {
      debugPrint('updateWorkspace error: $e');
      if (ref.mounted) state = state.copyWith(isBusy: false);
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          l10n.workspaceUpdateErrorToast,
          describeAuthError(e, l10n).message,
        ),
      );
    }
  }

  Future<ActionResult> deleteWorkspace() async {
    if (state.isBusy) return const ActionResult.ignored();
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final selection = ref.read(selectedWorkspaceIdProvider.notifier);
    final wasSelected = ref.read(selectedWorkspaceIdProvider) == workspace.id;
    state = state.copyWith(isBusy: true);
    try {
      await ref
          .read(workspaceRepositoryProvider)
          .deleteWorkspace(workspace.id, callerUid: uid);

      // Also when the screen is gone: the selection outlives it.
      if (wasSelected) await selection.clear();
      if (ref.mounted) {
        state = state.copyWith(isBusy: false, dirty: false);
      }
      return ActionResult.success(
        feedback: ActionFeedback(
          FeedbackTone.success,
          l10n.workspaceDeletedToast,
        ),
      );
    } catch (e) {
      debugPrint('deleteWorkspace error: $e');
      if (ref.mounted) state = state.copyWith(isBusy: false);
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          l10n.workspaceDeleteErrorToast,
          describeAuthError(e, l10n).message,
        ),
      );
    }
  }
}
