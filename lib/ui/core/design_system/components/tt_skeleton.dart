import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A placeholder block. Compose several inside one [TTSkeletonGroup], which
/// pulses them together and reads "Loading" once.
class TTSkeleton extends StatelessWidget {
  const TTSkeleton.box({
    super.key,
    this.width,
    required double this.height,
    this.borderRadius = AppShape.controlRadius,
  }) : _isLine = false;

  /// One line of body text at the current text scale. Null [width] fills the
  /// available width.
  const TTSkeleton.line({super.key, this.width})
    : height = null,
      borderRadius = const BorderRadius.all(Radius.circular(AppSpace.x1)),
      _isLine = true;

  const TTSkeleton.circle({super.key, required double size})
    : width = size,
      height = size,
      borderRadius = AppShape.pillRadius,
      _isLine = false;

  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final bool _isLine;

  @override
  Widget build(BuildContext context) {
    final block = DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceSunken,
        borderRadius: borderRadius,
      ),
    );
    if (!_isLine) return SizedBox(width: width, height: height, child: block);

    // The bar has the height of the letters, the box that of the line.
    final style = DefaultTextStyle.of(context).style;
    final size = MediaQuery.textScalerOf(
      context,
    ).scale(style.fontSize ?? context.type.body.fontSize!);
    return Container(
      width: width,
      height: size * (style.height ?? context.type.body.height!),
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(width: double.infinity, height: size * 0.8, child: block),
    );
  }
}

/// Fades its placeholders slowly in and out as one, and stands still when the
/// system asks for reduced motion.
class TTSkeletonGroup extends StatefulWidget {
  const TTSkeletonGroup({super.key, required this.child});

  final Widget child;

  @override
  State<TTSkeletonGroup> createState() => _TTSkeletonGroupState();
}

class _TTSkeletonGroupState extends State<TTSkeletonGroup>
    with SingleTickerProviderStateMixin {
  static const double _faintest = 0.4;

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.slow * 3,
    value: 1,
  );
  late final Animation<double> _opacity = _pulse.drive(
    Tween(
      begin: _faintest,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeInOut)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _pulse
        ..stop()
        ..value = 1;
    } else if (!_pulse.isAnimating) {
      // Resolves only when stopped, which dispose does.
      _pulse.repeat(reverse: true).ignore();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.l10n.dsLayoutLoading,
      child: ExcludeSemantics(
        child: IgnorePointer(
          // The pulse repaints the placeholders and nothing around them.
          child: RepaintBoundary(
            child: FadeTransition(opacity: _opacity, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// A placeholder with the geometry of a [TTListRow].
class TTSkeletonRow extends StatelessWidget {
  const TTSkeletonRow({
    super.key,
    this.leading = true,
    this.subtitle = true,
    this.margin,
    this.titleWidthFactor = 0.6,
  });

  /// Whether the real rows have a leading glyph.
  final bool leading;
  final bool subtitle;
  final double? margin;
  final double titleWidthFactor;

  @override
  Widget build(BuildContext context) {
    return TTListRow(
      margin: margin,
      leading: leading ? const TTSkeleton.circle(size: AppIconSizes.sm) : null,
      title: FractionallySizedBox(
        widthFactor: titleWidthFactor,
        child: const TTSkeleton.line(),
      ),
      subtitle: subtitle
          ? FractionallySizedBox(
              widthFactor: titleWidthFactor / 2,
              child: const TTSkeleton.line(),
            )
          : null,
    );
  }
}

/// [rows] placeholder rows. Cut off, not overflowing, in a short space.
class TTSkeletonList extends StatelessWidget {
  const TTSkeletonList({
    super.key,
    this.rows = 6,
    this.leading = true,
    this.subtitle = true,
    this.margin,
  });

  final int rows;
  final bool leading;
  final bool subtitle;
  final double? margin;

  /// Titles of unequal length read as text, equal ones as a table.
  static const _widths = [0.7, 0.5, 0.6, 0.8, 0.45];

  @override
  Widget build(BuildContext context) {
    return TTSkeletonGroup(
      child: SingleChildScrollView(
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            for (var i = 0; i < rows; i++)
              TTSkeletonRow(
                leading: leading,
                subtitle: subtitle,
                margin: margin,
                titleWidthFactor: _widths[i % _widths.length],
              ),
          ],
        ),
      ),
    );
  }
}
