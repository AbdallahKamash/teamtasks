import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Shows [child] in a panel under the widget that [context] belongs to,
/// starting at its start edge. Escape and a tap outside close it.
///
/// Like `showTTMenu`, but for content that is more than a list of labels.
Future<void> showWorkspacePopover(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final box = context.findRenderObject()! as RenderBox;
  final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
  final anchor = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.closeLabel,
    // Like a menu, it does not dim the page.
    barrierColor: context.colors.canvas.withValues(alpha: 0),
    transitionDuration: AppMotion.reduced(context)
        ? Duration.zero
        : AppMotion.base,
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: AppMotion.enter,
        reverseCurve: AppMotion.exit,
      ),
      child: child,
    ),
    pageBuilder: (context, _, _) => CustomSingleChildLayout(
      delegate: _UnderAnchor(
        anchor: anchor,
        direction: Directionality.of(context),
        insets:
            MediaQuery.paddingOf(context) + MediaQuery.viewInsetsOf(context),
      ),
      child: _Panel(title: title, child: child),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final menu = PopupMenuTheme.of(context);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Material(
        color: menu.color ?? context.colors.surface,
        elevation: menu.elevation ?? 0,
        shadowColor: menu.shadowColor,
        surfaceTintColor: menu.surfaceTintColor,
        shape:
            menu.shape ??
            const RoundedRectangleBorder(
              borderRadius: AppShape.containerRadius,
            ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.x4,
                AppSpace.x4,
                AppSpace.x4,
                AppSpace.x2,
              ),
              child: Semantics(
                header: true,
                child: Text(title, style: context.type.heading),
              ),
            ),
            Flexible(child: child),
            const SizedBox(height: AppSpace.x1),
          ],
        ),
      ),
    );
  }
}

/// Below [anchor] and flush with its start edge, moved back on screen where it
/// would leave it.
class _UnderAnchor extends SingleChildLayoutDelegate {
  const _UnderAnchor({
    required this.anchor,
    required this.direction,
    required this.insets,
  });

  static const double _width = 360;
  static const double _maxHeight = 560;
  static const double _edge = AppSpace.x4;
  static const double _gap = AppSpace.x1;

  final Rect anchor;
  final TextDirection direction;

  /// What the system and the keyboard cover.
  final EdgeInsets insets;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final free = insets.deflateSize(constraints.biggest);
    final width = math.min(_width, free.width - 2 * _edge);
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: math.max(0, math.min(_maxHeight, free.height - 2 * _edge)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    double within(double value, double min, double max) =>
        value.clamp(min, math.max(min, max));
    final x = direction == TextDirection.ltr
        ? anchor.left
        : anchor.right - child.width;
    return Offset(
      within(
        x,
        insets.left + _edge,
        size.width - insets.right - _edge - child.width,
      ),
      within(
        anchor.bottom + _gap,
        insets.top + _edge,
        size.height - insets.bottom - _edge - child.height,
      ),
    );
  }

  @override
  bool shouldRelayout(_UnderAnchor old) =>
      old.anchor != anchor ||
      old.direction != direction ||
      old.insets != insets;
}
