import 'dart:async';

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

/// What a [TTSwipeAction] is filled with once letting go would run it.
enum TTSwipeTone {
  /// Ink.
  neutral,
  positive,

  /// Only for actions that destroy something.
  signal,
}

/// Dragging [child] from the start edge towards the end edge uncovers an action
/// and, when let go past [threshold] or with a fast fling, runs it. The row
/// always returns to its place.
///
/// Screen readers offer the action under [label], on the row's own node: the
/// child is merged into one node, so it must not contain other controls. A
/// drag is easy to miss, so offer the action somewhere visible, too.
class TTSwipeAction extends StatefulWidget {
  const TTSwipeAction({
    super.key,
    required this.child,
    required this.label,
    required this.icon,
    required this.onTriggered,
    this.enabled = true,
    this.tone = TTSwipeTone.neutral,
  });

  /// How much of the width has to be dragged to run the action, and how far
  /// the row follows at most.
  static const double threshold = 0.35;
  static const double limit = 0.5;

  /// The speed of a fling that counts, in dp per second, and the part of the
  /// width it has to cover. Slower or shorter ones are taken for a slip.
  static const double flingVelocity = 1500;
  static const double minFling = 0.1;

  final Widget child;
  final String label;
  final IconData icon;
  final VoidCallback onTriggered;

  /// When false the row stays put and has no action.
  final bool enabled;
  final TTSwipeTone tone;

  @override
  State<TTSwipeAction> createState() => _TTSwipeActionState();
}

class _TTSwipeActionState extends State<TTSwipeAction>
    with SingleTickerProviderStateMixin {
  /// The dragged fraction of the width.
  late final AnimationController _drag = AnimationController(
    vsync: this,
    upperBound: TTSwipeAction.limit,
  );

  /// Whether letting go now runs the action.
  bool _armed = false;

  /// Whether this drag has given its haptic. Hovering around the threshold
  /// gives no second one.
  bool _felt = false;

  /// Whether the system took the pointer away, as for an incoming call. The
  /// recognizer reports that as the end of the drag all the same.
  bool _interrupted = false;

  double get _forward =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  @override
  void didUpdateWidget(TTSwipeAction old) {
    super.didUpdateWidget(old);
    // The gesture that would have ended it is gone.
    if (old.enabled && !widget.enabled) {
      _armed = false;
      _return();
    }
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  void _feel() {
    if (_felt) return;
    _felt = true;
    unawaited(AppHaptics.selection());
  }

  void _onStart(DragStartDetails _) {
    _felt = false;
    _interrupted = false;
  }

  void _onUpdate(DragUpdateDetails details) {
    final width = context.size?.width ?? 0;
    if (width == 0) return;
    _drag.value += details.delta.dx * _forward / width;
    final armed = _drag.value >= TTSwipeAction.threshold;
    if (armed == _armed) return;
    if (armed) _feel();
    setState(() => _armed = armed);
  }

  void _onEnd(DragEndDetails details) {
    final flung =
        details.velocity.pixelsPerSecond.dx * _forward >=
            TTSwipeAction.flingVelocity &&
        _drag.value >= TTSwipeAction.minFling;
    final run = !_interrupted && (_armed || flung);
    _onCancel();
    if (!run) return;
    _feel();
    widget.onTriggered();
  }

  void _onCancel() {
    if (_armed) setState(() => _armed = false);
    _return();
  }

  void _return() => unawaited(
    _drag.animateBack(
      0,
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
      curve: AppMotion.exit,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return MergeSemantics(
      child: Semantics(
        customSemanticsActions: enabled
            ? {CustomSemanticsAction(label: widget.label): widget.onTriggered}
            : null,
        child: Listener(
          onPointerCancel: (_) => _interrupted = true,
          child: GestureDetector(
            excludeFromSemantics: true,
            onHorizontalDragStart: enabled ? _onStart : null,
            onHorizontalDragUpdate: enabled ? _onUpdate : null,
            onHorizontalDragEnd: enabled ? _onEnd : null,
            onHorizontalDragCancel: enabled ? _onCancel : null,
            child: AnimatedBuilder(
              animation: _drag,
              // Kept in the same place in the tree whether dragged or not, so
              // that the row keeps its state.
              builder: (context, child) => Stack(
                children: [
                  if (_drag.value > 0) Positioned.fill(child: _track(context)),
                  FractionalTranslation(
                    translation: Offset(_forward * _drag.value, 0),
                    child: child,
                  ),
                ],
              ),
              child: ColoredBox(
                color: context.colors.canvas,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _track(BuildContext context) {
    final colors = context.colors;
    final (fill, onFill, onTrack) = switch (widget.tone) {
      TTSwipeTone.neutral => (
        colors.textPrimary,
        colors.canvas,
        colors.textPrimary,
      ),
      TTSwipeTone.positive => (colors.positive, colors.canvas, colors.positive),
      TTSwipeTone.signal => (colors.signal, colors.onSignal, colors.signalText),
    };
    final ink = _armed ? onFill : onTrack;
    return ExcludeSemantics(
      child: ColoredBox(
        color: _armed ? fill : colors.surfaceSunken,
        child: FractionallySizedBox(
          widthFactor: TTSwipeAction.limit,
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppBreakpoints.margin(context),
            ),
            child: Row(
              spacing: AppSpace.x2,
              children: [
                Icon(widget.icon, size: AppIconSizes.md, color: ink),
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodyStrong.copyWith(color: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
