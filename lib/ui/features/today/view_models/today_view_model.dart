import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

  /// So that regrouping without a change rebuilds nothing.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodayUiState &&
          other.workspaceId == workspaceId &&
          other.error == error &&
          listEquals(_listsOf(other.groups), _listsOf(groups)) &&
          (other.groups == null) == (groups == null);

  @override
  int get hashCode =>
      Object.hash(workspaceId, error, Object.hashAll(_listsOf(groups)));

  /// The tasks of all groups, each group closed by its length.
  static List<Object> _listsOf(TodayGroups? groups) => [
    if (groups != null)
      for (final group in [
        groups.overdue,
        groups.dueToday,
        groups.awaitingMyReview,
        groups.returnedToMe,
        groups.upcoming,
      ]) ...[...group, group.length],
  ];
}

final todayViewModelProvider =
    NotifierProvider.autoDispose<TodayViewModel, TodayUiState>(
      TodayViewModel.new,
    );

/// The Today screen of the selected workspace.
class TodayViewModel extends Notifier<TodayUiState> {
  @override
  TodayUiState build() {
    final workspaceId = ref.watch(
      workspaceSelectionProvider.select(
        (s) => s is WorkspaceSelected ? s.workspace.id : null,
      ),
    );
    if (workspaceId == null) return const TodayUiState();

    final loaded = ref.watch(todayGroupsProvider(workspaceId));
    if (loaded.value case final groups?) {
      return TodayUiState(workspaceId: workspaceId, groups: groups);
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
