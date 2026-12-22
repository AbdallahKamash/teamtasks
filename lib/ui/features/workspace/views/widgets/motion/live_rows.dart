import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

enum LiveRowPhase { settled, entering, leaving }

/// Follows a list that changes while it is on screen, and tells the rows that
/// came or went since from the ones that were there all along.
///
/// Give [update] the whole list on every build, not a filtered part of it, so
/// that searching does not look like people coming and going. It returns the
/// list with the rows that are on their way out still in place; draw each in a
/// [LiveRow] with its [phaseOf]. The first list, and the first of another
/// `scope`, is taken as it is.
class LiveRows<T> {
  LiveRows({required this.idOf, required this.onSettled});

  final String Function(T item) idOf;

  /// Called when the leaving rows are gone and the list has to be drawn again.
  final VoidCallback onSettled;

  final _phases = <String, LiveRowPhase>{};
  List<T>? _shown;
  Object? _scope;
  Timer? _timer;

  LiveRowPhase phaseOf(String id) => _phases[id] ?? LiveRowPhase.settled;

  bool isLeaving(String id) => phaseOf(id) == LiveRowPhase.leaving;

  /// [quiet] says which rows change without motion, such as one the user has
  /// just removed. Null [items] are still loading.
  List<T> update(
    List<T>? items, {
    Object? scope,
    bool Function(String id)? quiet,
  }) {
    if (items == null || scope != _scope) {
      _timer?.cancel();
      _phases.clear();
      _shown = items;
      _scope = scope;
      return items ?? const [];
    }
    final before = _shown;
    if (before == null) return _shown = items;

    final known = {for (final item in before) idOf(item)};
    final now = {for (final item in items) idOf(item)};
    var changed = false;
    for (final id in now) {
      if (known.contains(id) && !isLeaving(id)) continue;
      _phases.remove(id);
      if (known.contains(id) || (quiet?.call(id) ?? false)) continue;
      _phases[id] = LiveRowPhase.entering;
      changed = true;
    }

    final shown = [...items];
    String? previous;
    for (final item in before) {
      final id = idOf(item);
      if (!now.contains(id)) {
        if (quiet?.call(id) ?? false) {
          _phases.remove(id);
          continue;
        }
        if (!isLeaving(id)) {
          _phases[id] = LiveRowPhase.leaving;
          changed = true;
        }
        final after = shown.indexWhere((other) => idOf(other) == previous);
        shown.insert(after + 1, item);
      }
      previous = id;
    }
    if (changed) {
      _timer?.cancel();
      _timer = Timer(LiveRow.duration, _settle);
    }
    return _shown = shown;
  }

  void _settle() {
    _shown = [
      for (final item in _shown ?? <T>[])
        if (!isLeaving(idOf(item))) item,
    ];
    _phases.clear();
    onSettled();
  }

  void dispose() => _timer?.cancel();
}

/// Lets a row of a [LiveRows] list grow and fade in, or shrink and fade out.
/// With reduced motion it only fades in, and is gone at once.
///
/// Keep it around settled rows too, so that they keep their state.
class LiveRow extends StatefulWidget {
  const LiveRow({super.key, required this.phase, required this.child});

  static const Duration duration = AppMotion.base;

  final LiveRowPhase phase;
  final Widget child;

  @override
  State<LiveRow> createState() => _LiveRowState();
}

class _LiveRowState extends State<LiveRow> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: LiveRow.duration,
    value: widget.phase == LiveRowPhase.entering ? 0 : 1,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enter,
    reverseCurve: AppMotion.exit,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.value == 0 && widget.phase == LiveRowPhase.entering) {
      _controller
        ..duration = AppMotion.resolve(context, LiveRow.duration)
        ..forward();
    }
  }

  @override
  void didUpdateWidget(LiveRow old) {
    super.didUpdateWidget(old);
    if (old.phase == widget.phase) return;
    if (widget.phase == LiveRowPhase.leaving) {
      if (AppMotion.reduced(context)) {
        _controller.value = 0;
      } else {
        _controller.reverse();
      }
    } else if (old.phase == LiveRowPhase.leaving) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaving = widget.phase == LiveRowPhase.leaving;
    return IgnorePointer(
      ignoring: leaving,
      child: ExcludeFocus(
        excluding: leaving,
        child: ExcludeSemantics(
          excluding: leaving,
          child: SizeTransition(
            sizeFactor: AppMotion.reduced(context) && !leaving
                ? kAlwaysCompleteAnimation
                : _curve,
            alignment: AlignmentDirectional.topStart,
            child: FadeTransition(opacity: _curve, child: widget.child),
          ),
        ),
      ),
    );
  }
}
