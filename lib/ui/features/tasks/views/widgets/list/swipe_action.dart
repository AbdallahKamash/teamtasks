import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

/// Dragging [child] towards the end edge uncovers an action and, when let go
/// past the threshold, runs it. A quick flick does nothing.
///
/// A shortcut only: whatever it does has to be available elsewhere too, so it
/// is hidden from assistive technology.
class SwipeAction extends StatefulWidget {
  const SwipeAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onTriggered,
    required this.child,
  });

  /// How much of the width has to be dragged to run the action, and how far
  /// the row follows at most.
  static const double threshold = 0.35;
  static const double limit = 0.5;

  final String label;
  final IconData icon;
  final VoidCallback onTriggered;
  final Widget child;

  @override
  State<SwipeAction> createState() => _SwipeActionState();
}

class _SwipeActionState extends State<SwipeAction>
    with SingleTickerProviderStateMixin {
  /// The dragged fraction of the width.
  late final AnimationController _drag = AnimationController(
    vsync: this,
    upperBound: SwipeAction.limit,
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
    final forward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    _drag.value += details.delta.dx * forward / width;
    final armed = _drag.value >= SwipeAction.threshold;
    if (armed == _armed) return;
    if (armed) unawaited(AppHaptics.selection());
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
    if (triggered) widget.onTriggered();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = _armed ? colors.canvas : colors.textPrimary;
    return GestureDetector(
      excludeFromSemantics: true,
      onHorizontalDragUpdate: _onUpdate,
      onHorizontalDragEnd: (_) => _settle(run: true),
      onHorizontalDragCancel: () => _settle(run: false),
      child: AnimatedBuilder(
        animation: _drag,
        // Kept in the same place in the tree whether dragged or not, so that
        // the row keeps its state.
        builder: (context, child) => Stack(
          children: [
            if (_drag.value > 0)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: ColoredBox(
                    color: _armed ? colors.textPrimary : colors.surfaceSunken,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: SwipeAction.limit,
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: AppBreakpoints.margin(context),
                          ),
                          child: Row(
                            spacing: AppSpace.x2,
                            children: [
                              Icon(
                                widget.icon,
                                size: AppIconSizes.md,
                                color: ink,
                              ),
                              Flexible(
                                child: Text(
                                  widget.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.type.bodyStrong.copyWith(
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            FractionalTranslation(
              translation: Offset(
                Directionality.of(context) == TextDirection.rtl
                    ? -_drag.value
                    : _drag.value,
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
}
