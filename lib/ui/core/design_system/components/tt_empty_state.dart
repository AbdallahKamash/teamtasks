import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderConstrainedBox;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Says why there is nothing here and what to do about it: one line icon, one
/// sentence, one action.
class TTEmptyState extends StatelessWidget {
  const TTEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.fill,
  }) : assert((actionLabel == null) == (onAction == null));

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// See [TTStateLayout.fill].
  final bool? fill;

  @override
  Widget build(BuildContext context) {
    return TTStateLayout(
      icon: icon,
      iconColor: context.colors.textSecondary,
      title: title,
      message: message,
      fill: fill,
      action: actionLabel == null
          ? null
          : TTButton(label: actionLabel!, onPressed: onAction),
    );
  }
}

/// The arrangement shared by the empty and the error state.
///
/// Centred only when it is given the whole height of a compact screen.
/// Everywhere else (in a list, or on a wide layout) it starts at the start
/// margin like any other content.
class TTStateLayout extends StatelessWidget {
  const TTStateLayout({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.message,
    this.details,
    this.action,
    this.fill,
    this.live = false,
  });

  /// Longer lines are hard to read, most of all centred ones.
  static const double _maxWidth = 440;

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? message;
  final String? details;
  final Widget? action;

  /// Whether this is all the screen has to show. Null decides by whether the
  /// height is bounded.
  ///
  /// Set it to true inside `SliverFillRemaining(hasScrollBody: false)`, which
  /// asks for the natural height, something the automatic choice cannot give.
  final bool? fill;

  /// Whether [title] is read out when it appears.
  final bool live;

  @override
  Widget build(BuildContext context) {
    return switch (fill) {
      true => _filling(context),
      false => _inline(context),
      null => LayoutBuilder(
        builder: (context, constraints) => constraints.hasBoundedHeight
            // Scrolls when large text needs more than the screen.
            ? SingleChildScrollView(
                primary: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: _filling(context),
                ),
              )
            : _inline(context),
      ),
    };
  }

  Widget _filling(BuildContext context) {
    final centred = context.windowClass == WindowClass.compact;
    return Align(
      alignment: centred ? Alignment.center : AlignmentDirectional.topStart,
      heightFactor: 1,
      child: _padded(context, centred: centred),
    );
  }

  Widget _inline(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: _padded(context, centred: false),
  );

  Widget _padded(BuildContext context, {required bool centred}) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppBreakpoints.margin(context),
      vertical: AppSpace.x8,
    ),
    child: _MaxWidth(_maxWidth, child: _content(context, centred: centred)),
  );

  Widget _content(BuildContext context, {required bool centred}) {
    final colors = context.colors;
    final type = context.type;
    final align = centred ? TextAlign.center : TextAlign.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centred
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppIconSizes.lg, color: iconColor),
        const SizedBox(height: AppSpace.x3),
        Semantics(
          container: true,
          header: true,
          liveRegion: live,
          child: Text(title, style: type.heading, textAlign: align),
        ),
        if (message != null) ...[
          const SizedBox(height: AppSpace.x1),
          Text(
            message!,
            style: type.body.copyWith(color: colors.textSecondary),
            textAlign: align,
          ),
        ],
        if (details != null) ...[
          const SizedBox(height: AppSpace.x2),
          Text(details!, style: type.caption, textAlign: align),
        ],
        if (action != null) ...[const SizedBox(height: AppSpace.x5), action!],
      ],
    );
  }
}

/// A [ConstrainedBox] that also says how tall it is at that width. The original
/// answers for the full width, where text needs fewer lines, and
/// `SliverFillRemaining` would then leave too little room for it.
class _MaxWidth extends SingleChildRenderObjectWidget {
  const _MaxWidth(this.width, {required super.child});

  final double width;

  @override
  RenderConstrainedBox createRenderObject(BuildContext context) =>
      _RenderMaxWidth(additionalConstraints: BoxConstraints(maxWidth: width));
}

class _RenderMaxWidth extends RenderConstrainedBox {
  _RenderMaxWidth({required super.additionalConstraints});

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(
        math.min(width, additionalConstraints.maxWidth),
      );

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(
        math.min(width, additionalConstraints.maxWidth),
      );
}
