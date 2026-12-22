import 'dart:async';

import 'package:flutter/rendering.dart' show SliverConstraints;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_avatar_action.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_destination.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';

/// The page of a shell destination: a large title that collapses, the avatar,
/// then [slivers] on the full width of the page. Scrolls to the top when its
/// destination is tapped again.
///
/// The end of the page stays clear of the navigation bar and the "New task"
/// button. Slivers bring their own margins, as rows and section headers do.
///
/// ```dart
/// ShellScreen(
///   title: context.l10n.shellToday,
///   onRefresh: () => ref.refresh(myOpenTasksProvider(id).future),
///   slivers: [
///     SliverList.builder(
///       itemCount: tasks.length,
///       itemBuilder: (_, i) => TaskRow(task: tasks[i], now: now),
///     ),
///   ],
/// )
/// ```
///
/// On compact and medium widths, where there is no sidebar, a row under the
/// title names the selected workspace and opens the switcher, unless
/// [showWorkspaceSwitcher] is false.
///
/// For an empty or an error state, pass one sliver that does not scroll:
///
/// ```dart
/// SliverFillRemaining(
///   hasScrollBody: false,
///   child: TTErrorState(message: message, onRetry: retry, fill: true),
/// )
/// ```
///
/// There is no `Scaffold` in it: the shell provides one.
class ShellScreen extends ConsumerStatefulWidget {
  const ShellScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    required this.slivers,
    this.onRefresh,
    this.controller,
    this.showWorkspaceSwitcher = true,
  });

  final String title;
  final String? subtitle;

  /// Shown before the avatar.
  final List<Widget> actions;
  final List<Widget> slivers;

  /// Adds pull-to-refresh.
  final Future<void> Function()? onRefresh;

  /// For a screen that has to read or set the scroll position.
  final ScrollController? controller;

  /// Whether the row that names the selected workspace is shown on compact and
  /// medium widths. Turn it off on a screen that spans all workspaces, or that
  /// names the workspace itself.
  final bool showWorkspaceSwitcher;

  @override
  ConsumerState<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<ShellScreen> {
  /// The height of a floating action button and its distance from the edge.
  static const double _floatingAction = AppSpace.x14 + AppSpace.x4;

  final ScrollController _ownController = ScrollController();

  ScrollController get _controller => widget.controller ?? _ownController;

  @override
  void dispose() {
    _ownController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_controller.hasClients) return;
    if (AppMotion.reduced(context)) {
      _controller.jumpTo(0);
    } else {
      unawaited(
        _controller.animateTo(
          0,
          duration: AppMotion.slow,
          curve: AppMotion.standard,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ShellTabScope.maybeOf(context);
    ref.listen(shellTabReselectProvider, (_, event) {
      if (event != null && event.tab == tab) _scrollToTop();
    });
    final padding = MediaQuery.paddingOf(context);
    final besideFloatingAction =
        (tab?.offersNewTask ?? false) &&
        ShellAvatarAction.isShown(context) &&
        ref.watch(canAddTasksProvider);

    final onRefresh = widget.onRefresh;
    final view = CustomScrollView(
      controller: _controller,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: [
        TTTopBar.large(
          title: widget.title,
          subtitle: widget.subtitle,
          actions: [
            ...widget.actions,
            if (ShellAvatarAction.isShown(context)) const ShellAvatarAction(),
          ],
        ),
        if (widget.showWorkspaceSwitcher && ShellAvatarAction.isShown(context))
          const SliverToBoxAdapter(
            child: WorkspaceSwitcherButton(compact: true),
          ),
        ...widget.slivers,
        _EndGap(
          padding.bottom +
              AppSpace.x8 +
              (besideFloatingAction ? _floatingAction : 0),
        ),
      ],
    );
    if (onRefresh == null) return view;
    return RefreshIndicator.adaptive(
      edgeOffset: padding.top + TTTopBar.minHeight,
      onRefresh: onRefresh,
      child: view,
    );
  }
}

/// Empty space after the last row. Left out below a `SliverFillRemaining`,
/// which would otherwise scroll for no reason.
class _EndGap extends StatelessWidget {
  const _EndGap(this.height);

  final double height;

  static bool _isFilled(SliverConstraints constraints) =>
      (constraints.precedingScrollExtent - constraints.viewportMainAxisExtent)
          .abs() <
      0.5;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) => SliverToBoxAdapter(
      child: SizedBox(height: _isFilled(constraints) ? 0 : height),
    ),
  );
}
