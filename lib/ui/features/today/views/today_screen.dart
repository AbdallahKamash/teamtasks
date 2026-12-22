import 'dart:async';

import 'package:flutter/rendering.dart'
    show RenderAbstractViewport, RenderSliver;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/services/task_grouping.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/quick_add_sheet.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';
import 'package:teamtasks/ui/features/today/view_models/today_view_model.dart';
import 'package:teamtasks/ui/features/today/views/widgets/today_numerals.dart';
import 'package:teamtasks/ui/features/today/views/widgets/today_section.dart';

/// What needs the user today, most pressing for others first.
///
/// The shell provides the "New task" action, the connection banner and the
/// states without a workspace.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final _scroll = ScrollController();
  final _numerals = GlobalKey();
  final _overdue = GlobalKey();
  final _dueToday = GlobalKey();
  final _toReview = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final done = await ref.read(todayViewModelProvider.notifier).refresh();
    if (!mounted || done) return;
    // Without groups the screen itself says that loading failed.
    if (ref.read(todayViewModelProvider).groups == null) return;
    TTSnackbar.error(context, context.l10n.tasksLoadError);
  }

  /// Where to scroll for [section] to start right under the top bar.
  double? _offsetOf(GlobalKey section) {
    final first = _numerals.currentContext?.findRenderObject();
    if (first is! RenderSliver || !_scroll.hasClients) return null;
    // Only the top bar is pinned before the numerals.
    final pinned =
        first.constraints.precedingScrollExtent -
        RenderAbstractViewport.of(first).getOffsetToReveal(first, 0).offset;
    final offset = TodaySection.offsetOf(section, pinnedExtent: pinned);
    if (offset == null) return null;
    final position = _scroll.position;
    return offset.clamp(position.minScrollExtent, position.maxScrollExtent);
  }

  Future<void> _showSection(GlobalKey section) async {
    final target = _offsetOf(section);
    if (target == null) return;
    if (AppMotion.reduced(context)) {
      _scroll.jumpTo(target);
      await WidgetsBinding.instance.endOfFrame;
    } else {
      await _scroll.animateTo(
        target,
        duration: AppMotion.slow,
        curve: AppMotion.standard,
      );
      // The user took over.
      if (!mounted || !_scroll.hasClients) return;
      if ((_scroll.offset - target).abs() > 1) return;
    }
    // The rows passed on the way are measured now, no longer estimated.
    if (!mounted) return;
    final exact = _offsetOf(section);
    if (exact != null && (exact - _scroll.offset).abs() > 0.5) {
      _scroll.jumpTo(exact);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(todayViewModelProvider);
    final now = ref.watch(nowProvider);
    final groups = state.groups;

    return ShellScreen(
      title: l10n.shellToday,
      subtitle: _date(l10n, now),
      controller: _scroll,
      onRefresh: _refresh,
      slivers: [
        if (state.error == null)
          SliverToBoxAdapter(
            key: _numerals,
            child: TodayNumerals(numerals: _numeralsOf(l10n, state)),
          ),
        if (groups == null && state.error != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: TTErrorState(
              message: l10n.tasksLoadError,
              onRetry: () => unawaited(_refresh()),
              fill: true,
            ),
          )
        else if (groups == null)
          const TodayPageWidth(sliver: SliverToBoxAdapter(child: _Loading()))
        else if (groups.isEmpty)
          SliverFillRemaining(hasScrollBody: false, child: _allClear(l10n))
        else
          ..._sections(l10n, state.workspaceId!, groups, now),
      ],
    );
  }

  /// "Tuesday, 22 December", in Western digits in every language.
  static String _date(AppLocalizations l10n, DateTime now) {
    String format(String pattern) => (DateFormat(
      pattern,
      l10n.localeName,
    )..useNativeDigits = false).format(now.toLocal());
    return l10n.tdyDate(format('EEEE'), format('d MMMM'));
  }

  List<TodayNumeral> _numeralsOf(AppLocalizations l10n, TodayUiState state) {
    TodayNumeral numeral(
      int count,
      String caption,
      String Function(int) spoken,
      GlobalKey section, {
      bool needsAttention = false,
    }) => TodayNumeral(
      count: state.isLoading ? null : count,
      caption: caption,
      semanticLabel: spoken(count),
      needsAttention: needsAttention,
      onTap: count == 0 ? null : () => unawaited(_showSection(section)),
    );
    return [
      numeral(
        state.overdueCount,
        l10n.tdyOverdue,
        l10n.tdyOverdueCount,
        _overdue,
        needsAttention: true,
      ),
      numeral(
        state.dueTodayCount,
        l10n.tdyDueToday,
        l10n.tdyDueTodayCount,
        _dueToday,
      ),
      numeral(
        state.toReviewCount,
        l10n.tdyToReview,
        l10n.tdyToReviewCount,
        _toReview,
      ),
    ];
  }

  Widget _allClear(AppLocalizations l10n) {
    final canAdd = ref.watch(canAddTasksProvider);
    return TTEmptyState(
      fill: true,
      icon: AppIcons.check,
      title: l10n.tdyAllClear,
      message: l10n.tdyAllClearMessage,
      actionLabel: canAdd ? l10n.addTaskTitle : null,
      onAction: canAdd ? () => unawaited(showQuickAddSheet(context)) : null,
    );
  }

  List<Widget> _sections(
    AppLocalizations l10n,
    String workspaceId,
    TodayGroups groups,
    DateTime now,
  ) {
    // The names arrive when they arrive; the rows do not wait for them.
    final members = ref.watch(workspaceContextProvider(workspaceId)).value;

    TaskRow row(TaskModel task, {Widget? trailing}) => TaskRow(
      task: task,
      now: now,
      showAssignee: false,
      trailing: trailing,
      onTap: () => unawaited(context.push<void>(AppRoutes.taskDetail(task.id))),
    );
    // Under review the task is assigned to the reviewer, so name the worker.
    TaskRow reviewRow(TaskModel task) {
      final worker = members?.memberById(task.workerId);
      return row(task, trailing: worker == null ? null : _Submitter(worker));
    }

    return [
      for (final (key, title, tasks, builder) in [
        (_toReview, l10n.tdyNeedsReview, groups.awaitingMyReview, reviewRow),
        (null, l10n.tdyReturned, groups.returnedToMe, row),
        (_overdue, l10n.tdyOverdue, groups.overdue, row),
        (_dueToday, l10n.tdyDueToday, groups.dueToday, row),
        (null, l10n.tdyUpcoming, groups.upcoming, row),
      ])
        if (tasks.isNotEmpty)
          TodayPageWidth(
            key: ValueKey(title),
            sliver: TodaySection(
              key: key,
              title: title,
              tasks: tasks,
              rowBuilder: builder,
            ),
          ),
    ];
  }
}

/// Who handed the task in, at the end of a row to review.
class _Submitter extends StatelessWidget {
  const _Submitter(this.worker);

  static const double _size = 24;

  final WorkspaceMemberModel worker;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.tdySubmittedBy(worker.displayName),
    excludeSemantics: true,
    child: TTAvatar(
      name: worker.displayName,
      imageUrl: worker.pfp,
      size: _size,
    ),
  );
}

/// Placeholder rows under the rule of a section header.
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        height: TTSectionHeaderDelegate.extentFor(context),
        margin: EdgeInsetsDirectional.symmetric(
          horizontal: AppBreakpoints.margin(context),
        ),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: context.colors.line)),
        ),
      ),
      const TTSkeletonList(),
    ],
  );
}
