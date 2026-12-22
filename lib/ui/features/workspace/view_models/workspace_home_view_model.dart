import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'workspace_home_view_model.g.dart';

/// What the user is doing to the whole workspace.
enum WorkspaceExit { leaving, deleting }

/// The actions of the workspace's home page. The state is the one that is
/// running, or null.
@riverpod
class WorkspaceHomeViewModel extends _$WorkspaceHomeViewModel {
  @override
  WorkspaceExit? build(String workspaceId) => null;

  /// Reads the page's data again. Returns false when that failed.
  Future<bool> refresh() async {
    ref
      ..invalidate(workspaceIdsProvider)
      ..invalidate(workspacesProvider)
      ..invalidate(rolePermissionsProvider(workspaceId))
      ..invalidate(doneTasksProvider(workspaceId));
    try {
      await Future.wait([
        ref.refresh(workspaceMembersProvider(workspaceId).future),
        ref.refresh(myOpenTasksProvider(workspaceId).future),
      ]).withReadTimeout();
      return true;
    } on Object {
      return false;
    }
  }

  /// Fails with an explanation for admins, who have to hand the workspace
  /// over or delete it.
  Future<ActionResult> leave() {
    final l10n = ref.read(appLocalizationsProvider);
    final repository = ref.read(membershipRepositoryProvider);
    return _run(
      WorkspaceExit.leaving,
      (uid) => repository.leaveWorkspace(workspaceId, uid: uid),
      done: l10n.acctLeftWorkspaceToast,
      failed: l10n.acctLeaveErrorTitle,
    );
  }

  /// Deletes the workspace for everyone.
  Future<ActionResult> delete() {
    final l10n = ref.read(appLocalizationsProvider);
    final repository = ref.read(workspaceRepositoryProvider);
    return _run(
      WorkspaceExit.deleting,
      (uid) => repository.deleteWorkspace(workspaceId, callerUid: uid),
      done: l10n.workspaceDeletedToast,
      failed: l10n.workspaceDeleteErrorToast,
    );
  }

  Future<ActionResult> _run(
    WorkspaceExit exit,
    Future<void> Function(String uid) action, {
    required String done,
    required String failed,
  }) async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (state != null || uid == null) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    // The page may move on to another workspace before the server answers,
    // which disposes this view model.
    final container = ref.container;
    state = exit;
    try {
      await action(uid);
      await _selectAnother(container);
      return ActionResult.success(
        feedback: ActionFeedback(FeedbackTone.success, done),
      );
    } on Object catch (e) {
      debugPrint('Workspace ${exit.name} failed: $e');
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          failed,
          describeAuthError(e, l10n).message,
        ),
      );
    } finally {
      if (ref.mounted) state = null;
    }
  }

  /// Names the next workspace rather than only clearing the choice: until the
  /// live list catches up, its first entry may be the one that just went.
  Future<void> _selectAnother(ProviderContainer container) async {
    final chosen = container.read(selectedWorkspaceIdProvider);
    final shown = container.read(selectedWorkspaceProvider)?.id;
    if (chosen != workspaceId && shown != workspaceId) return;
    final next = container
        .read(workspacesProvider)
        .value
        ?.where((w) => w.id != workspaceId)
        .firstOrNull;
    final selection = container.read(selectedWorkspaceIdProvider.notifier);
    await (next == null ? selection.clear() : selection.select(next.id));
  }
}
