import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

enum TTButtonVariant {
  /// Solid ink.
  primary,

  /// Outlined.
  secondary,

  /// No outline and no fill.
  ghost,

  /// Solid signal. Only for actions that destroy something.
  destructive,
}

enum TTButtonSize {
  sm(36, AppSpace.x3),
  md(44, AppSpace.x4),
  lg(52, AppSpace.x5);

  const TTButtonSize(this.height, this.horizontalPadding);

  /// The visual height at 100% text. Larger text grows the button.
  final double height;
  final double horizontalPadding;
}

/// The text button. The tappable area is at least 48 dp tall at every size.
///
/// A label that does not fit wraps to a second line and the button grows.
///
/// A null [onPressed] disables it. While [loading] it keeps its size, shows a
/// progress indicator and ignores taps.
class TTButton extends StatelessWidget {
  const TTButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TTButtonVariant.primary,
    this.size = TTButtonSize.md,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final TTButtonVariant variant;
  final TTButtonSize size;
  final IconData? icon;
  final bool loading;

  /// Fills the available width.
  final bool expand;

  /// Read instead of [label] when the label alone is ambiguous.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final style = ttButtonStyle(
      context,
      variant: variant,
      enabled: onPressed != null,
      minimumSize: Size(size.height, size.height),
      padding: EdgeInsets.symmetric(
        horizontal: size.horizontalPadding,
        vertical: AppSpace.x1,
      ),
    );
    final foreground = style.foregroundColor!.resolve(const {})!;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppIconSizes.md, color: foreground),
          const SizedBox(width: AppSpace.x2),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            // Keeps the icon beside the text when it wraps.
            textWidthBasis: TextWidthBasis.longestLine,
          ),
        ),
      ],
    );

    final button = TextButton(
      onPressed: loading ? null : withSelectionHaptic(onPressed),
      clipBehavior: Clip.none,
      style: style,
      child: Semantics(
        label: semanticLabel ?? label,
        value: loading ? context.l10n.dsLayoutLoading : null,
        child: ExcludeSemantics(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(visible: !loading, child: content),
              if (loading)
                SizedBox.square(
                  dimension: AppIconSizes.sm,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foreground,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Adds the selection haptic to [callback], unless it gives another one right
/// away. Null stays null, so a disabled control stays disabled.
VoidCallback? withSelectionHaptic(VoidCallback? callback) {
  if (callback == null) return null;
  return () => AppHaptics.around(callback);
}

/// Press and hover feedback: a wash of [ink] and nothing else.
WidgetStateProperty<Color?> ttOverlay(Color ink) =>
    WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) {
        return ink.withValues(alpha: 0.12);
      }
      if (states.contains(WidgetState.hovered)) {
        return ink.withValues(alpha: 0.06);
      }
      return Colors.transparent;
    });

/// The style shared by the text, icon and chip buttons of the design system.
///
/// [enabled] is passed in rather than read from the widget states, because a
/// loading button ignores taps without looking disabled.
ButtonStyle ttButtonStyle(
  BuildContext context, {
  required TTButtonVariant variant,
  required bool enabled,
  required Size minimumSize,
  required EdgeInsetsGeometry padding,
}) {
  final colors = context.colors;
  final (background, foreground, border) = switch (variant) {
    TTButtonVariant.primary when enabled => (
      colors.textPrimary,
      colors.canvas,
      null,
    ),
    TTButtonVariant.destructive when enabled => (
      colors.signal,
      colors.onSignal,
      null,
    ),
    TTButtonVariant.primary ||
    TTButtonVariant.destructive => (colors.line, colors.textTertiary, null),
    TTButtonVariant.secondary => (
      Colors.transparent,
      enabled ? colors.textPrimary : colors.textTertiary,
      enabled ? colors.lineStrong : colors.line,
    ),
    TTButtonVariant.ghost => (
      Colors.transparent,
      enabled ? colors.textPrimary : colors.textTertiary,
      null,
    ),
  };

  return ButtonStyle(
    elevation: const WidgetStatePropertyAll(0),
    backgroundColor: WidgetStatePropertyAll(background),
    foregroundColor: WidgetStatePropertyAll(foreground),
    iconColor: WidgetStatePropertyAll(foreground),
    overlayColor: ttOverlay(foreground),
    // Set explicitly: the default is a plain arrow everywhere but on the web.
    mouseCursor: WidgetStateMouseCursor.clickable,
    splashFactory: NoSplash.splashFactory,
    textStyle: WidgetStatePropertyAll(context.type.bodyStrong),
    minimumSize: WidgetStatePropertyAll(minimumSize),
    padding: WidgetStatePropertyAll(padding),
    side: WidgetStatePropertyAll(
      border == null ? BorderSide.none : BorderSide(color: border),
    ),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: AppShape.controlRadius),
    ),
    // Set explicitly: desktop defaults shrink both.
    tapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    animationDuration: AppMotion.resolve(context, AppMotion.fast),
    backgroundBuilder: (context, states, child) => TTFocusRing(
      focused: states.contains(WidgetState.focused),
      child: child ?? const SizedBox.shrink(),
    ),
  );
}

/// Paints the 2 dp focus ring around [child] without taking part in layout.
///
/// Shown only while the app is driven by keyboard or another non-touch input.
class TTFocusRing extends StatefulWidget {
  const TTFocusRing({
    super.key,
    required this.focused,
    required this.child,
    this.radius = AppShape.control,
    this.offset = outside,
    this.color,
  });

  /// The gap between the control and the ring.
  static const double outside = 2;

  /// For full-width rows, whose outside may be off screen or clipped.
  static const double inside = -2;

  static const double width = 2;

  final bool focused;
  final double radius;
  final double offset;

  /// The focus colour when null. Set it when the ring is drawn on an ink fill.
  final Color? color;
  final Widget child;

  @override
  State<TTFocusRing> createState() => _TTFocusRingState();
}

class _TTFocusRingState extends State<TTFocusRing> {
  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onModeChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onModeChanged);
    super.dispose();
  }

  void _onModeChanged(FocusHighlightMode _) {
    if (mounted && widget.focused) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final visible =
        widget.focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return CustomPaint(
      foregroundPainter: visible
          ? TTFocusRingPainter(
              color: widget.color ?? context.colors.focus,
              radius: widget.radius,
              offset: widget.offset,
            )
          : null,
      child: widget.child,
    );
  }
}

/// A [TTFocusRing] that shows while something inside [child] has the focus. For
/// controls that do not say so themselves.
class TTFocusWithin extends StatefulWidget {
  const TTFocusWithin({
    super.key,
    this.radius = AppShape.control,
    this.offset = TTFocusRing.outside,
    required this.child,
  });

  final double radius;
  final double offset;
  final Widget child;

  @override
  State<TTFocusWithin> createState() => _TTFocusWithinState();
}

class _TTFocusWithinState extends State<TTFocusWithin> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: TTFocusRing(
      focused: _focused,
      radius: widget.radius,
      offset: widget.offset,
      child: widget.child,
    ),
  );
}

class TTFocusRingPainter extends CustomPainter {
  const TTFocusRingPainter({
    required this.color,
    required this.radius,
    required this.offset,
  });

  final Color color;
  final double radius;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    // The stroke is centred on its path, so move half a stroke further out.
    final grow = offset + (offset < 0 ? -1 : 1) * TTFocusRing.width / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(grow),
        Radius.circular((radius + grow).clamp(0, double.infinity)),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = TTFocusRing.width
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(TTFocusRingPainter old) =>
      old.color != color || old.radius != radius || old.offset != offset;
}

/// The touch surface behind rows, segments and field triggers: overlay
/// feedback, focus ring and selection haptic.
class TTTappable extends StatefulWidget {
  const TTTappable({
    super.key,
    required this.onTap,
    required this.child,
    this.color = Colors.transparent,
    this.overlayInk,
    this.borderRadius = BorderRadius.zero,
    this.focusRadius = AppShape.control,
    this.focusOffset = TTFocusRing.inside,
    this.focusColor,
    this.onFocusChange,
    this.focusNode,
    this.haptic = true,
  });

  final VoidCallback? onTap;
  final Color color;

  /// The colour of press and hover feedback; ink when null.
  final Color? overlayInk;
  final BorderRadius borderRadius;
  final double focusRadius;
  final double focusOffset;

  /// See [TTFocusRing.color].
  final Color? focusColor;
  final ValueChanged<bool>? onFocusChange;
  final FocusNode? focusNode;

  /// Whether a tap gives the selection haptic. Turn it off while a tap changes
  /// nothing, as on the choice that is already made.
  final bool haptic;
  final Widget child;

  @override
  State<TTTappable> createState() => _TTTappableState();
}

class _TTTappableState extends State<TTTappable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return TTFocusRing(
      focused: _focused,
      radius: widget.focusRadius,
      offset: widget.focusOffset,
      color: widget.focusColor,
      child: AnimatedContainer(
        duration: AppMotion.resolve(context, AppMotion.fast),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: widget.borderRadius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            focusNode: widget.focusNode,
            onTap: widget.haptic
                ? withSelectionHaptic(widget.onTap)
                : widget.onTap,
            onFocusChange: (focused) {
              setState(() => _focused = focused);
              widget.onFocusChange?.call(focused);
            },
            borderRadius: widget.borderRadius,
            mouseCursor: WidgetStateMouseCursor.clickable,
            splashFactory: NoSplash.splashFactory,
            overlayColor: ttOverlay(
              widget.overlayInk ?? context.colors.textPrimary,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
