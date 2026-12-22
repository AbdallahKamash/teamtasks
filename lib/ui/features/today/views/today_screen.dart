import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_grouping.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/quick_add_sheet.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/live_rows.dart';
import 'package:teamtasks/ui/features/today/view_models/today_view_model.dart';
import 'package:teamtasks/ui/features/today/views/widgets/today_numerals.dart';
import 'package:teamtasks/ui/features/today/views/widgets/today_row.dart';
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
  final _numerals = GlobalKey();
  final _returned = GlobalKey();
  final _overdue = GlobalKey();
  final _dueToday = GlobalKey();
  final _toReview = GlobalKey();
  final _upcoming = GlobalKey();

  Future<void> _refresh() async {
    final done = await ref.read(todayViewModelProvider.notifier).refresh();
    if (!mounted || done) return;
    // Without groups the screen itself says that loading failed.
    if (ref.read(todayViewModelProvider).groups == null) return;
    TTSnackbar.error(context, context.l10n.tasksLoadError);
  }

  void _showSection(GlobalKey section) {
    final target = section.currentContext;
    if (target == null) return;
    // Only the top bar is pinned before the numerals.
    unawaited(scrollToSection(target, firstContent: _numerals.currentContext));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(todayViewModelProvider);
    final today = ref.watch(
      nowProvider.select((now) => DateUtils.dateOnly(now.toLocal())),
    );
    final groups = state.groups;

    return ShellScreen(
      title: l10n.shellToday,
      subtitle: _date(l10n, today),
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
          _sections(l10n, groups),
      ],
    );
  }

  /// "Tuesday, 22 December", in Western digits in every language.
  static String _date(AppLocalizations l10n, DateTime day) {
    String format(String pattern) => (DateFormat(
      pattern,
      l10n.localeName,
    )..useNativeDigits = false).format(day);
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
      onTap: count == 0 ? null : () => _showSection(section),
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

  Widget _sections(AppLocalizations l10n, TodayGroups groups) {
    final sections = [
      (_toReview, l10n.tdyNeedsReview, groups.awaitingMyReview),
      (_returned, l10n.tdyReturned, groups.returnedToMe),
      (_overdue, l10n.tdyOverdue, groups.overdue),
      (_dueToday, l10n.tdyDueToday, groups.dueToday),
      (_upcoming, l10n.tdyUpcoming, groups.upcoming),
    ];
    final titles = {for (final (key, title, _) in sections) key: title};
    // Together, so that a task can leave one section and enter another.
    return LiveRows<(GlobalKey, TaskModel)>(
      groups: [
        for (final (key, _, tasks) in sections)
          if (tasks.isNotEmpty)
            (key: key, items: [for (final task in tasks) (key, task)]),
      ],
      idOf: (row) => row.$2.id,
      inputsOf: (row) => row,
      rowBuilder: (row) =>
          TodayRow(task: row.$2, toReview: row.$1 == _toReview),
      groupBuilder: (group, rows) => TodayPageWidth(
        sliver: TodaySection(
          key: group.key as GlobalKey,
          title: titles[group.key]!,
          count: group.items.length,
          rows: rows,
        ),
      ),
    );
  }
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
