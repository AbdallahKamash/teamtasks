import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/view_models/local_task_changes.dart';

/// Rows under one header, or all of them. [key] tells the groups apart.
typedef LiveGroup<T> = ({Object key, List<T> items});

/// Lists as a sliver, in which rows that come and go because somebody else
/// changed something grow in and fade out.
///
/// Everything else takes effect at once: the first rows, the user's own
/// changes (see [LocalTaskChanges]), a new [resetKey], and what happened while
/// the list was covered by another page.
///
/// Rows are built lazily and kept: a row is built again only when what
/// [inputsOf] returns for it changes.
class LiveRows<T extends Object> extends ConsumerStatefulWidget {
  const LiveRows({
    super.key,
    required this.groups,
    required this.idOf,
    required this.rowBuilder,
    required this.inputsOf,
    this.groupBuilder,
    this.resetKey,
  });

  /// After the rows first show, a cached answer may still be followed by the
  /// one of the server. That is loading, not news.
  static const loading = Duration(seconds: 1);

  final List<LiveGroup<T>> groups;

  /// Unique within a group.
  final String Function(T item) idOf;
  final Widget Function(T item) rowBuilder;

  /// Everything that [rowBuilder] depends on for this item, compared with `==`.
  final Object Function(T item) inputsOf;

  /// Frames the sliver [rows] of a group. The group is empty while its last
  /// rows leave.
  final Widget Function(LiveGroup<T> group, Widget rows)? groupBuilder;

  /// What the user chose to see: tab, filters, order, page. When it changes
  /// the rows are simply replaced.
  final Object? resetKey;

  @override
  ConsumerState<LiveRows<T>> createState() => _LiveRowsState<T>();
}

class _Row<T> {
  const _Row(this.id, this.item, {this.animation, this.leaving = false});

  final String id;
  final T item;

  /// Null once the row has come to rest.
  final AnimationController? animation;
  final bool leaving;
}

class _Group<T> {
  const _Group(this.live, this.rows);

  final LiveGroup<T> live;

  /// The items of [live], and between them the rows on their way out.
  final List<_Row<T>> rows;
}

class _LiveRowsState<T extends Object> extends ConsumerState<LiveRows<T>>
    with TickerProviderStateMixin {
  late List<_Group<T>> _shown;
  final _running = <AnimationController>[];
  final _built = <(Object, String), ({Object inputs, Widget row})>{};
  late Duration _since;

  /// Whether the page was covered until just now.
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    _since = _frameTime;
    _shown = _atRest();
  }

  static Duration get _frameTime =>
      SchedulerBinding.instance.currentSystemFrameTimeStamp;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) {
      _covered = true;
    } else if (_covered) {
      // What was missed arrives with this frame or the next.
      _afterFrame(() => _afterFrame(() => _covered = false));
    }
  }

  void _afterFrame(VoidCallback callback) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) callback();
      })
      ..ensureVisualUpdate();
  }

  @override
  void didUpdateWidget(LiveRows<T> old) {
    super.didUpdateWidget(old);
    final reset = old.resetKey != widget.resetKey;
    if (reset) _since = _frameTime;
    if (reset ||
        _covered ||
        _frameTime - _since < LiveRows.loading ||
        ref.read(localTaskChangesProvider).active) {
      _stop();
      _shown = _atRest();
    } else {
      _merge();
    }
    _forget();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  void _stop() {
    for (final animation in _running) {
      animation.dispose();
    }
    _running.clear();
  }

  List<_Group<T>> _atRest() => [
    for (final group in widget.groups)
      _Group(group, [
        for (final item in group.items) _Row(widget.idOf(item), item),
      ]),
  ];

  void _merge() {
    // One of each for everything that changes at once, made when needed.
    AnimationController? enter;
    AnimationController? exit;
    AnimationController entering() => enter ??= _controller(AppMotion.base);
    AnimationController leaving() => exit ??= _controller(AppMotion.fast);

    List<_Row<T>> merge(List<_Row<T>> before, List<T> items) {
      final known = {
        for (final row in before)
          if (!row.leaving) row.id: row,
      };
      final next = [
        for (final item in items)
          if (widget.idOf(item) case final id)
            _Row(
              id,
              item,
              animation: known.containsKey(id)
                  ? known[id]!.animation
                  : entering(),
            ),
      ];
      final ids = {for (final row in next) row.id};
      return _weave(
        before,
        next,
        idOf: (row) => row.id,
        leave: (row) => ids.contains(row.id)
            ? null
            : row.leaving
            ? row
            : _Row(row.id, row.item, animation: leaving(), leaving: true),
      );
    }

    final before = {for (final group in _shown) group.live.key: group};
    final keys = {for (final group in widget.groups) group.key};
    _shown = _weave(
      _shown,
      [
        for (final live in widget.groups)
          _Group(live, merge(before[live.key]?.rows ?? const [], live.items)),
      ],
      idOf: (group) => group.live.key,
      leave: (group) => keys.contains(group.live.key)
          ? null
          : _Group((
              key: group.live.key,
              items: const [],
            ), merge(group.rows, const [])),
    );

    for (final animation in [enter, exit].nonNulls) {
      animation.forward().then((_) => _finish(animation)).ignore();
    }
  }

  /// [next] with everything of [before] that [leave] keeps, each after what it
  /// used to follow.
  static List<E> _weave<E>(
    List<E> before,
    List<E> next, {
    required Object Function(E) idOf,
    required E? Function(E) leave,
  }) {
    final ids = next.map(idOf).toSet();
    final following = <Object?, List<E>>{};
    Object? anchor;
    for (final old in before) {
      if (leave(old) case final kept?) {
        (following[anchor] ??= []).add(kept);
      } else if (ids.contains(idOf(old))) {
        anchor = idOf(old);
      }
    }
    return [
      ...?following[null],
      for (final entry in next) ...[entry, ...?following[idOf(entry)]],
    ];
  }

  AnimationController _controller(Duration duration) {
    final controller = AnimationController(
      vsync: this,
      duration: AppMotion.reduced(context) ? AppMotion.fast : duration,
    );
    _running.add(controller);
    return controller;
  }

  void _finish(AnimationController animation) {
    if (!mounted || !_running.remove(animation)) return;
    setState(() {
      _shown = [
        for (final group in _shown)
          if ([
                for (final row in group.rows)
                  if (row.animation != animation)
                    row
                  else if (!row.leaving)
                    _Row(row.id, row.item),
              ]
              case final rows when rows.isNotEmpty)
            _Group(group.live, rows),
      ];
    });
    animation.dispose();
  }

  /// Drops the built rows of items that are gone.
  void _forget() {
    final ids = {
      for (final group in _shown)
        for (final row in group.rows) (group.live.key, row.id),
    };
    _built.removeWhere((id, _) => !ids.contains(id));
  }

  Widget _rowOf(Object group, _Row<T> row) {
    final id = (group, row.id);
    final inputs = widget.inputsOf(row.item);
    final built = _built[id];
    if (built != null && built.inputs == inputs) return built.row;
    final fresh = widget.rowBuilder(row.item);
    _built[id] = (inputs: inputs, row: fresh);
    return fresh;
  }

  Widget _rows(_Group<T> group) {
    final rows = group.rows;
    Map<String, int>? indexes;
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (_, i) => _LiveRow(
        key: ValueKey(rows[i].id),
        animation: rows[i].animation,
        leaving: rows[i].leaving,
        child: _rowOf(group.live.key, rows[i]),
      ),
      findChildIndexCallback: (key) => (indexes ??= {
        for (final (i, row) in rows.indexed) row.id: i,
      })[(key as ValueKey<String>).value],
    );
  }

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      for (final group in _shown)
        KeyedSubtree(
          key: ValueKey(group.live.key),
          child:
              widget.groupBuilder?.call(group.live, _rows(group)) ??
              _rows(group),
        ),
    ],
  );
}

/// The same widgets whether the row moves or not, so that it keeps its state.
class _LiveRow extends StatelessWidget {
  const _LiveRow({
    super.key,
    required this.animation,
    required this.leaving,
    required this.child,
  });

  final Animation<double>? animation;
  final bool leaving;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return IgnorePointer(
      ignoring: leaving,
      child: ExcludeSemantics(
        excluding: leaving,
        child: ExcludeFocus(
          excluding: leaving,
          child: AnimatedBuilder(
            animation: animation ?? kAlwaysCompleteAnimation,
            builder: (context, child) {
              final value = animation?.value ?? 1;
              final shown = leaving
                  ? 1 - AppMotion.exit.transform(value)
                  : AppMotion.enter.transform(value);
              return ClipRect(
                clipBehavior: shown < 1 && !reduced ? Clip.hardEdge : Clip.none,
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: reduced ? 1 : shown,
                  child: Opacity(opacity: shown, child: child),
                ),
              );
            },
            child: child,
          ),
        ),
      ),
    );
  }
}
