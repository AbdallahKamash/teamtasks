import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

/// Dragging [child] towards the end edge uncovers [label] and, when let go
/// past the threshold, calls [onTriggered]. A quick flick does nothing. The
/// row always returns to its place.
///
/// A shortcut only: the same action has to be available elsewhere, so it is
/// hidden from assistive technology.
class InboxSwipe extends StatefulWidget {
  const InboxSwipe({
    super.key,
    required this.label,
    required this.icon,
    required this.onTriggered,
    required this.child,
  });

  /// The dragged fraction of the width that triggers, and the most a row
  /// follows the finger.
  static const double threshold = 0.35;
  static const double limit = 0.5;

  final String label;
  final IconData icon;

  /// Null when there is nothing to do; the row then stays put.
  final VoidCallback? onTriggered;
  final Widget child;

  @override
  State<InboxSwipe> createState() => _InboxSwipeState();
}

class _InboxSwipeState extends State<InboxSwipe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drag = AnimationController(
    vsync: this,
    upperBound: InboxSwipe.limit,
  );
  bool _armed = false;

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  void _onUpdate(DragUpdateDetails details) {
    final width = context.size?.width ?? 0;
    if (width == 0) return;
    final forward = context.isRtlText ? -1 : 1;
    _drag.value += details.delta.dx * forward / width;
    final armed = _drag.value >= InboxSwipe.threshold;
    if (armed == _armed) return;
    if (armed) unawaited(AppHaptics.medium());
    setState(() => _armed = armed);
  }

  void _settle({required bool run}) {
    final triggered = run && _armed;
    if (_armed) setState(() => _armed = false);
    unawaited(
      _drag.animateBack(
        0,
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
        curve: AppMotion.exit,
      ),
    );
    if (triggered) widget.onTriggered?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = widget.onTriggered != null;
    return GestureDetector(
      excludeFromSemantics: true,
      onHorizontalDragUpdate: enabled ? _onUpdate : null,
      onHorizontalDragEnd: enabled ? (_) => _settle(run: true) : null,
      onHorizontalDragCancel: enabled ? () => _settle(run: false) : null,
      child: AnimatedBuilder(
        animation: _drag,
        builder: (context, child) => Stack(
          children: [
            if (_drag.value > 0) Positioned.fill(child: _action(context)),
            FractionalTranslation(
              translation: Offset(
                context.isRtlText ? -_drag.value : _drag.value,
                0,
              ),
              child: child,
            ),
          ],
        ),
        child: ColoredBox(color: colors.canvas, child: widget.child),
      ),
    );
  }

  Widget _action(BuildContext context) {
    final colors = context.colors;
    final ink = _armed ? colors.canvas : colors.textPrimary;
    return ExcludeSemantics(
      child: ColoredBox(
        color: _armed ? colors.textPrimary : colors.surfaceSunken,
        child: FractionallySizedBox(
          widthFactor: InboxSwipe.limit,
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

extension on BuildContext {
  bool get isRtlText => Directionality.of(this) == TextDirection.rtl;
}
