import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Names a group of rows: title at the start edge, count at the end edge, and
/// a hairline under both.
///
/// With [onToggle] the whole header collapses and expands its group.
class TTSectionHeader extends StatelessWidget {
  const TTSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.action,
    this.expanded,
    this.onToggle,
    this.margin,
    this.maxLines = 2,
  });

  static const double minHeight = 48;

  final String title;
  final int? count;

  /// A small button before the count.
  final Widget? action;

  /// Whether the group is open. Needed for the chevron to show.
  final bool? expanded;
  final VoidCallback? onToggle;

  /// Start and end padding; the page margin when null.
  final double? margin;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final open = expanded ?? true;

    final header = Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: margin ?? AppBreakpoints.margin(context),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: minHeight),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpace.x2,
                        ),
                        child: Text(
                          title,
                          maxLines: maxLines,
                          overflow: TextOverflow.ellipsis,
                          style: type.label,
                        ),
                      ),
                    ),
                    if (expanded != null) ...[
                      const SizedBox(width: AppSpace.x1),
                      AnimatedRotation(
                        // Closed, the chevron points along the reading
                        // direction, towards the hidden rows.
                        turns: open
                            ? 0
                            : Directionality.of(context) == TextDirection.rtl
                            ? 0.25
                            : -0.25,
                        duration: AppMotion.resolve(context, AppMotion.fast),
                        curve: AppMotion.standard,
                        child: Icon(
                          AppIcons.chevronDown,
                          size: AppIconSizes.sm,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (action != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: AppSpace.x2),
                  child: action,
                ),
              if (count != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: AppSpace.x3),
                  child: Text('$count', style: type.label.tabular),
                ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      header: true,
      button: onToggle == null ? null : true,
      expanded: expanded,
      child: onToggle == null
          ? header
          : TTTappable(onTap: onToggle, child: header),
    );
  }
}

/// A [TTSectionHeader] that stays at the top of a [CustomScrollView] while its
/// group scrolls under it. Put it and the group's rows in a
/// `SliverMainAxisGroup` so that the next header pushes it out.
class TTStickySectionHeader extends StatelessWidget {
  const TTStickySectionHeader({
    super.key,
    required this.title,
    this.count,
    this.action,
    this.expanded,
    this.onToggle,
    this.margin,
  });

  final String title;
  final int? count;
  final Widget? action;
  final bool? expanded;
  final VoidCallback? onToggle;
  final double? margin;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: TTSectionHeaderDelegate(
        extent: TTSectionHeaderDelegate.extentFor(context),
        header: TTSectionHeader(
          title: title,
          count: count,
          action: action,
          expanded: expanded,
          onToggle: onToggle,
          margin: margin,
          maxLines: 1,
        ),
      ),
    );
  }
}

/// Pins [header] on the canvas colour at a fixed [extent].
class TTSectionHeaderDelegate extends SliverPersistentHeaderDelegate {
  const TTSectionHeaderDelegate({required this.header, required this.extent});

  /// The height of a one-line header at the current text scale, including a
  /// button in its action slot.
  static double extentFor(BuildContext context) {
    final style = context.type.bodyStrong;
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return math.max(
      TTSectionHeader.minHeight,
      (line + AppSpace.x4).ceilToDouble(),
    );
  }

  final Widget header;
  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: context.colors.canvas,
    child: SizedBox.expand(child: header),
  );

  @override
  bool shouldRebuild(TTSectionHeaderDelegate old) =>
      old.header != header || old.extent != extent;
}
