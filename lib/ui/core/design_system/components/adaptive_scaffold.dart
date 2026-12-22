import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

@immutable
class AdaptiveDestination {
  const AdaptiveDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;

  /// The filled variant.
  final IconData selectedIcon;

  /// Shown as a small signal counter when above zero.
  final int badgeCount;
}

/// The frame of the primary screens: a bottom bar on compact widths, a rail at
/// the start edge on medium ones and a sidebar on expanded and wider.
///
/// [body] keeps its state when the window crosses a breakpoint.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.index,
    required this.onDestinationSelected,
    required this.body,
    this.sidebarHeader,
    this.sidebarFooter,
    this.floatingAction,
    this.banner,
  }) : assert(destinations.length >= 2);

  static const double railWidth = 80;
  static const double sidebarWidth = 264;

  /// The start and end padding inside the sidebar. Give it to the rows in
  /// [sidebarHeader] and [sidebarFooter].
  static const double sidebarMargin = AppSpace.x5;

  final List<AdaptiveDestination> destinations;
  final int index;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;

  /// Above the sidebar's destinations; not shown on narrower widths.
  final Widget? sidebarHeader;

  /// At the bottom of the sidebar; not shown on narrower widths.
  final Widget? sidebarFooter;
  final Widget? floatingAction;

  /// A strip above the body and below the status bar.
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final windowClass = context.windowClass;
    final compact = windowClass == WindowClass.compact;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final sideWidth = switch (windowClass) {
      WindowClass.compact => 0.0,
      WindowClass.medium => railWidth,
      WindowClass.expanded || WindowClass.large => sidebarWidth,
    };

    // The side navigation is beside the Scaffold, not in it, so that snackbars
    // line up with the body and never cover the navigation.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compact)
          _SideNavigation(
            key: const ValueKey(_Part.navigation),
            width: sideWidth,
            child: windowClass == WindowClass.medium
                ? _Rail(
                    destinations: destinations,
                    index: index,
                    onSelected: onDestinationSelected,
                  )
                : _Sidebar(
                    destinations: destinations,
                    index: index,
                    onSelected: onDestinationSelected,
                    header: sidebarHeader,
                    footer: sidebarFooter,
                  ),
          ),
        Expanded(
          key: const ValueKey(_Part.body),
          child: MediaQuery.removePadding(
            context: context,
            // The side navigation has taken the inset on its side.
            removeLeft: !compact && !rtl,
            removeRight: !compact && rtl,
            child: Scaffold(
              backgroundColor: context.colors.canvas,
              floatingActionButton: floatingAction,
              bottomNavigationBar: compact
                  ? _BottomBar(
                      destinations: destinations,
                      index: index,
                      onSelected: onDestinationSelected,
                    )
                  : null,
              body: _Body(banner: banner, child: body),
            ),
          ),
        ),
      ],
    );
  }
}

/// Keys that keep each part's state when a neighbour comes or goes.
enum _Part { navigation, body, banner, content }

/// Below the [Scaffold], whose MediaQuery no longer has the insets that the
/// bottom bar and the keyboard take.
class _Body extends StatelessWidget {
  const _Body({required this.banner, required this.child});

  final Widget? banner;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Column(
        children: [
          if (banner != null)
            SafeArea(
              key: const ValueKey(_Part.banner),
              bottom: false,
              child: banner!,
            ),
          Expanded(
            key: const ValueKey(_Part.content),
            child: Builder(
              builder: (context) => MediaQuery.removePadding(
                context: context,
                removeTop: banner != null,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppBreakpoints.contentMaxWidth,
                    ),
                    child: SizedBox.expand(child: child),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The start-side panel shared by the rail and the sidebar.
class _SideNavigation extends StatelessWidget {
  const _SideNavigation({super.key, required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: context.colors.canvas,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(color: context.colors.line),
          ),
        ),
        child: SafeArea(
          left: !rtl,
          right: rtl,
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.destinations,
    required this.index,
    required this.onSelected,
  });

  final List<AdaptiveDestination> destinations;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.canvas,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          // Icons stay level when one label takes two lines.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, destination) in destinations.indexed)
              Expanded(
                child: _StackedDestination(
                  destination: destination,
                  selected: i == index,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.destinations,
    required this.index,
    required this.onSelected,
  });

  final List<AdaptiveDestination> destinations;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, destination) in destinations.indexed)
            _StackedDestination(
              destination: destination,
              selected: i == index,
              onTap: () => onSelected(i),
            ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.destinations,
    required this.index,
    required this.onSelected,
    required this.header,
    required this.footer,
  });

  final List<AdaptiveDestination> destinations;
  final int index;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?header,
        Expanded(
          child: SingleChildScrollView(
            primary: false,
            padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, destination) in destinations.indexed)
                  _SidebarDestination(
                    destination: destination,
                    selected: i == index,
                    onTap: () => onSelected(i),
                  ),
              ],
            ),
          ),
        ),
        ?footer,
      ],
    );
  }
}

/// Selection feedback and semantics shared by every kind of destination.
class _Destination extends StatelessWidget {
  const _Destination({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.child,
    this.fill = false,
  });

  final AdaptiveDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final bool fill;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final count = destination.badgeCount;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: destination.label,
      value: count > 0 ? context.l10n.dsLayoutNewItems(count) : null,
      child: TTTappable(
        onTap: onTap,
        color: fill && selected
            ? context.colors.surfaceSunken
            : context.colors.surfaceSunken.withValues(alpha: 0),
        child: ExcludeSemantics(child: child),
      ),
    );
  }
}

/// Icon over label, for the bottom bar and the rail.
class _StackedDestination extends StatelessWidget {
  const _StackedDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  /// How far the badge reaches up from the bottom of the icon.
  static const double _badgeBottom = 12;
  static const double _badgeStart = 14;

  final AdaptiveDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.textPrimary : colors.textSecondary;
    // Room for a badge that grows with the text, whether or not one is shown,
    // so that the bar does not change height when it appears.
    final badgeOverhang =
        _Badge.heightOf(context) + _badgeBottom - AppIconSizes.lg;

    return _Destination(
      destination: destination,
      selected: selected,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpace.x1,
          right: AppSpace.x1,
          top: math.max(AppSpace.x2, badgeOverhang + AppSpace.x1),
          bottom: AppSpace.x2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  size: AppIconSizes.lg,
                  color: color,
                ),
                if (destination.badgeCount > 0)
                  PositionedDirectional(
                    start: _badgeStart,
                    bottom: _badgeBottom,
                    child: _Badge(destination.badgeCount),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.x1),
            _StackedLabel(
              destination.label,
              style: context.type.caption.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A centred label in the narrow share of a bar or rail.
///
/// It takes a second line when it is much too wide. Only a label that is
/// slightly too wide, or a single word wider than its share, is drawn smaller:
/// the alternative is to cut it.
class _StackedLabel extends StatelessWidget {
  const _StackedLabel(this.label, {required this.style});

  static const double _acceptableShrink = 0.85;

  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final oneLine = painter.width;
        final longestWord = painter.minIntrinsicWidth.ceilToDouble();
        painter.dispose();

        final available = constraints.maxWidth;
        final wrap = oneLine * _acceptableShrink > available;
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wrap
                  ? math.max(available, longestWord)
                  : double.infinity,
            ),
            child: Text(
              label,
              maxLines: wrap ? 2 : 1,
              textAlign: TextAlign.center,
              style: style,
            ),
          ),
        );
      },
    );
  }
}

class _SidebarDestination extends StatelessWidget {
  const _SidebarDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  static const double _minHeight = 48;

  final AdaptiveDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final color = selected ? colors.textPrimary : colors.textSecondary;

    return _Destination(
      destination: destination,
      selected: selected,
      onTap: onTap,
      fill: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AdaptiveScaffold.sidebarMargin,
            vertical: AppSpace.x2,
          ),
          child: Row(
            children: [
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: AppIconSizes.lg,
                color: color,
              ),
              const SizedBox(width: AppSpace.x3),
              Expanded(
                child: Text(
                  destination.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: (selected ? type.bodyStrong : type.body).copyWith(
                    color: color,
                  ),
                ),
              ),
              if (destination.badgeCount > 0) ...[
                const SizedBox(width: AppSpace.x2),
                _Badge(destination.badgeCount),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The unread counter on a destination.
class _Badge extends StatelessWidget {
  const _Badge(this.count);

  static const double _verticalPadding = 2;
  static const int _max = 99;

  final int count;

  static double heightOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(context.type.caption.fontSize!) +
      2 * _verticalPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = heightOf(context);
    return Container(
      height: height,
      constraints: BoxConstraints(minWidth: height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.x1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.signal,
        borderRadius: AppShape.pillRadius,
      ),
      child: Text(
        count > _max ? '$_max+' : '$count',
        textDirection: TextDirection.ltr,
        style: context.type.caption.tabular.copyWith(
          color: colors.onSignal,
          height: 1,
        ),
      ),
    );
  }
}
