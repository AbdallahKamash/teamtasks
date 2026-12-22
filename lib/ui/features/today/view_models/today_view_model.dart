import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/domain/services/task_grouping.dart';

/// What the Today screen shows: the groups, else an error, else that they are
/// still loading.
@immutable
class TodayUiState {
  const TodayUiState({this.workspaceId, this.groups, this.error});

  /// The selected workspace. Null while there is none.
  final String? workspaceId;

  /// Null until the tasks have loaded once.
  final TodayGroups? groups;

  /// Why there are no [groups]. Null while a retry the user asked for runs.
  final Object? error;

  bool get isLoading => groups == null && error == null;

  // Each is the length of the section it leads to.
  int get overdueCount => groups?.overdue.length ?? 0;
  int get dueTodayCount => groups?.dueToday.length ?? 0;
  int get toReviewCount => groups?.awaitingMyReview.length ?? 0;
}

final todayViewModelProvider =
    NotifierProvider.autoDispose<TodayViewModel, TodayUiState>(
      TodayViewModel.new,
    );

/// The Today screen of the selected workspace.
class TodayViewModel extends Notifier<TodayUiState> {
  /// The groups shown last, and whose they are. They stay on screen when the
  /// tasks fail to load again, where [todayGroupsProvider] has only the error.
  ({String? uid, String workspaceId, TodayGroups groups})? _last;

  @override
  TodayUiState build() {
    final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
    final workspaceId = ref.watch(
      workspaceSelectionProvider.select(
        (s) => s is WorkspaceSelected ? s.workspace.id : null,
      ),
    );
    if (workspaceId == null) return const TodayUiState();

    final loaded = ref.watch(todayGroupsProvider(workspaceId));
    if (loaded.value case final groups?) {
      _last = (uid: uid, workspaceId: workspaceId, groups: groups);
      return TodayUiState(workspaceId: workspaceId, groups: groups);
    }
    if (_last case final last?
        when last.uid == uid && last.workspaceId == workspaceId) {
      return TodayUiState(workspaceId: workspaceId, groups: last.groups);
    }
    // An automatic retry in the background still counts as failed.
    final failed = loaded.hasError && (!loaded.isLoading || loaded.retrying);
    return TodayUiState(
      workspaceId: workspaceId,
      error: failed ? loaded.error : null,
    );
  }

  /// Reads the tasks again. Returns false when that failed.
  Future<bool> refresh() async {
    final workspaceId = state.workspaceId;
    if (workspaceId == null) return true;
    try {
      await ref
          .refresh(myOpenTasksProvider(workspaceId).future)
          .withReadTimeout();
      return true;
    } on Object {
      return false;
    }
  }
}
