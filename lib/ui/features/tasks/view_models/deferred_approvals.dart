import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'deferred_approvals.g.dart';

/// How long an approval can be undone before it is written.
const kApprovalUndoWindow = Duration(seconds: 5);

/// Holds approvals during their undo window.
///
/// Approving a task schedules the write here instead of performing it, so
/// Undo simply cancels the timer: nothing reaches Firestore and the creator
/// is never notified. The provider is kept alive because the task screen
/// closes right after approving. The state is the set of task ids still
/// waiting. An approval pending when the app is killed is not written.
@Riverpod(keepAlive: true)
class DeferredApprovals extends _$DeferredApprovals {
  final _timers = <String, Timer>{};

  @override
  Set<String> build() {
    ref.onDispose(() {
      for (final timer in _timers.values) {
        timer.cancel();
      }
      _timers.clear();
    });
    return const {};
  }

  /// Runs [commit] after [delay] unless [cancel] is called for [taskId]
  /// first. Failures from [commit] go to [onError].
  void schedule(
    String taskId, {
    required Future<void> Function() commit,
    required void Function(Object error) onError,
    Duration delay = kApprovalUndoWindow,
  }) {
    _timers.remove(taskId)?.cancel();
    _timers[taskId] = Timer(delay, () async {
      _timers.remove(taskId);
      state = {...state}..remove(taskId);
      try {
        await commit();
      } on Object catch (e) {
        onError(e);
      }
    });
    state = {...state, taskId};
  }

  /// Cancels the pending approval of [taskId]. Returns false when there was
  /// none (it was already written, or never scheduled).
  bool cancel(String taskId) {
    final timer = _timers.remove(taskId);
    if (timer == null) return false;
    timer.cancel();
    state = {...state}..remove(taskId);
    return true;
  }
}
