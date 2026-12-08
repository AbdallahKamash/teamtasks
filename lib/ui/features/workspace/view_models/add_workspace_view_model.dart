import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';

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

  Future<bool> submit({
    required String name,
    required String description,
  }) async {
    if (state.isSubmitting) return false;

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      Toast.warning('حقل مطلوب', message: 'يرجى إدخال اسم مساحة العمل.');
      return false;
    }

    final user = ref.read(authStateProvider).value;
    if (user == null) return false;
    final userData = ref.read(currentUserDataProvider).value;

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
            userData?.displayName ?? user.displayName ?? 'مستخدم',
            user.email ?? '',
            creatorPfp: userData?.pfp ?? user.photoURL,
          );

      await ref.read(selectedWorkspaceIdProvider.notifier).select(workspaceId);
      await _waitUntilListed(workspaceId);

      if (ref.mounted) {
        state = state.copyWith(isSubmitting: false, dirty: false);
      }
      Toast.success('تم إنشاء مساحة العمل');
      return true;
    } catch (e) {
      debugPrint('createWorkspace error: $e');
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
      Toast.error(
        'تعذّر إنشاء مساحة العمل',
        message: describeAuthError(e).message,
      );
      return false;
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
