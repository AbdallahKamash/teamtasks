import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'add_workspace_view_model.g.dart';

@immutable
class AddWorkspaceUiState {
  const AddWorkspaceUiState({
    this.selectedColor = Colors.purple,
    this.isSubmitting = false,
    this.dirty = false,
  });

  final Color selectedColor;
  final bool isSubmitting;
  final bool dirty;

  AddWorkspaceUiState copyWith({
    Color? selectedColor,
    bool? isSubmitting,
    bool? dirty,
  }) {
    return AddWorkspaceUiState(
      selectedColor: selectedColor ?? this.selectedColor,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      dirty: dirty ?? this.dirty,
    );
  }
}

@riverpod
class AddWorkspaceViewModel extends _$AddWorkspaceViewModel {
  @override
  AddWorkspaceUiState build() => const AddWorkspaceUiState();

  void setColor(Color color) {
    state = state.copyWith(selectedColor: color, dirty: true);
  }

  void markDirty() {
    if (!state.dirty) state = state.copyWith(dirty: true);
  }

  /// The result's value is the new workspace's id.
  Future<ActionResult<String>> submit({
    required String name,
    required String description,
  }) async {
    if (state.isSubmitting) return const ActionResult.ignored();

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

    final user = ref.read(authStateProvider).value;
    if (user == null) return const ActionResult.ignored();
    final userData = ref.read(currentUserDataProvider).value;

    final selection = ref.read(selectedWorkspaceIdProvider.notifier);

    state = state.copyWith(isSubmitting: true);
    try {
      final trimmedDesc = description.trim();
      final workspace = WorkspaceModel(
        id: '',
        name: trimmedName,
        color: ColorUtils.colorToHex(state.selectedColor),
        createdAt: DateTime.now(),
        description: trimmedDesc.isEmpty ? null : trimmedDesc,
      );

      final workspaceId = await ref
          .read(workspaceRepositoryProvider)
          .createWorkspace(
            workspace,
            user.uid,
            userData?.displayName ?? user.displayName ?? l10n.defaultUserName,
            user.email ?? '',
            creatorPfp: userData?.pfp ?? user.photoURL,
          );

      await selection.select(workspaceId);
      if (ref.mounted) await _waitUntilListed(workspaceId);

      if (ref.mounted) {
        state = state.copyWith(isSubmitting: false, dirty: false);
      }
      return ActionResult.success(
        value: workspaceId,
        feedback: ActionFeedback(
          FeedbackTone.success,
          l10n.workspaceCreatedToast,
        ),
      );
    } catch (e) {
      debugPrint('createWorkspace error: $e');
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          l10n.workspaceCreateErrorToast,
          describeAuthError(e, l10n).message,
        ),
      );
    }
  }

  Future<void> _waitUntilListed(String workspaceId) async {
    bool listed(AsyncValue<List<WorkspaceModel>> v) =>
        v.value?.any((w) => w.id == workspaceId) ?? false;
    if (listed(ref.read(workspacesProvider))) return;

    final arrived = Completer<void>();
    final sub = ref.listen(workspacesProvider, (_, next) {
      if (listed(next) && !arrived.isCompleted) arrived.complete();
    });
    try {
      await arrived.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
    } finally {
      sub.close();
    }
  }
}
