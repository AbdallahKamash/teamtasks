import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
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

  Future<bool> save({
    required String name,
    required String description,
    required String logoUrl,
  }) async {
    if (state.isBusy) return false;

    final l10n = ref.read(appLocalizationsProvider);
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      Toast.warning(
        l10n.authRequiredFieldTitle,
        message: l10n.workspaceNameRequiredMessage,
      );
      return false;
    }

    final urlError = ValidationService.validateOptionalHttpUrl(logoUrl, l10n);
    if (urlError != null) {
      Toast.warning(l10n.invalidUrlToastTitle, message: urlError);
      return false;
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
      ref.invalidate(workspacesProvider);
      ref.invalidate(workspaceByIdProvider(workspace.id));

      if (ref.mounted) {
        state = state.copyWith(isBusy: false, dirty: false);
      }
      Toast.success(l10n.workspaceUpdatedToast);
      return true;
    } catch (e) {
      debugPrint('updateWorkspace error: $e');
      if (ref.mounted) state = state.copyWith(isBusy: false);
      Toast.error(
        l10n.workspaceUpdateErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    }
  }

  Future<bool> deleteWorkspace() async {
    if (state.isBusy) return false;
    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(isBusy: true);
    try {
      await ref
          .read(workspaceRepositoryProvider)
          .deleteWorkspace(
            workspace.id,
            callerUid: ref.read(authStateProvider).value?.uid,
          );

      if (ref.read(selectedWorkspaceIdProvider) == workspace.id) {
        await ref.read(selectedWorkspaceIdProvider.notifier).clear();
      }
      ref.invalidate(workspacesProvider);

      if (ref.mounted) {
        state = state.copyWith(isBusy: false, dirty: false);
      }
      Toast.success(l10n.workspaceDeletedToast);
      return true;
    } catch (e) {
      debugPrint('deleteWorkspace error: $e');
      if (ref.mounted) state = state.copyWith(isBusy: false);
      Toast.error(
        l10n.workspaceDeleteErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    }
  }
}
