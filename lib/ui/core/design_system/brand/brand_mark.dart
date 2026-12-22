import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The literal colours of the brand mark.
///
/// The mark is also drawn outside the app (launcher icons, splash screens), so
/// its colours are fixed here and do not follow the theme tokens.
abstract final class BrandMarkColors {
  static const Color ink = Color(0xFF111110);
  static const Color paper = Color(0xFFFBFBF9);
  static const Color signal = Color(0xFFD7331A);

  static const Color darkCanvas = Color(0xFF0E0E0D);
  static const Color darkInk = Color(0xFFF4F4F0);
  static const Color darkSignal = Color(0xFFFF6A4D);
}

/// The proportions of the mark, as fractions of its diameter.
///
/// The main parts sit on an eighth, so their edges land on whole pixels at 16,
/// 24, 32 and 48 px. Every rendering of the mark (this painter, the PNG icons
/// and the Android vectors) derives from these numbers. After changing one,
/// run `flutter test tool/brand/render_icons_test.dart`, and redraw the inline
/// SVG in `web/index.html` by hand.
abstract final class BrandMarkGeometry {
  /// Thickness of the dial ring.
  static const double ringWidth = 1 / 8;

  /// Thickness of the hand.
  static const double handWidth = 1 / 8;

  /// Radius of the dot the hand turns on. It is only a little wider than the
  /// hand: a larger dot makes the hand look like a thermometer.
  static const double hubRadius = 0.08;

  /// Empty space between the hand and any ink. It is a real gap, not a
  /// paper-coloured stroke, so the mark also works in one colour.
  static const double gap = 1 / 16;

  static const double innerRadius = 0.5 - ringWidth;

  /// Distance from the centre to the tip of the hand, round cap included.
  static const double handLength = innerRadius - gap;

  /// The x offset of the filled quarter's vertical edge from the centre.
  static const double quarterInset = handWidth / 2 + gap;

  /// How far the filled quarter runs under the ring, so that no seam shows
  /// where the two antialiased edges meet.
  static const double quarterRadius = innerRadius + ringWidth / 2;
}

/// Paints the TeamTasks mark: a clock dial whose first quarter is filled, with
/// one red hand at 12 o'clock.
///
/// The mark fills the shortest side of the canvas and is centred on it. It is
/// a clock face, so it never mirrors in right-to-left layouts.
class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({required this.ink, required this.signal});

  /// The mark's colours for a background of the given [brightness].
  const BrandMarkPainter.forBrightness(Brightness brightness)
    : ink = brightness == Brightness.dark
          ? BrandMarkColors.darkInk
          : BrandMarkColors.ink,
      signal = brightness == Brightness.dark
          ? BrandMarkColors.darkSignal
          : BrandMarkColors.signal;

  final Color ink;
  final Color signal;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final center = size.center(Offset.zero);

    final ring = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = BrandMarkGeometry.ringWidth * d;
    canvas.drawCircle(
      center,
      (0.5 - BrandMarkGeometry.ringWidth / 2) * d,
      ring,
    );
    canvas.drawPath(_quarter(center, d), Paint()..color = ink);

    final hand = Paint()
      ..color = signal
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = BrandMarkGeometry.handWidth * d;
    const reach =
        BrandMarkGeometry.handLength - BrandMarkGeometry.handWidth / 2;
    canvas
      ..drawLine(center, center.translate(0, -reach * d), hand)
      ..drawCircle(
        center,
        BrandMarkGeometry.hubRadius * d,
        Paint()..color = signal,
      );
  }

  static Path _quarter(Offset center, double d) {
    const inset = BrandMarkGeometry.quarterInset;
    const radius = BrandMarkGeometry.quarterRadius;
    final corner = center.translate(inset * d, 0);
    final top = math.sqrt(radius * radius - inset * inset) * d;

    return Path()
      ..moveTo(corner.dx, corner.dy)
      ..lineTo(corner.dx, corner.dy - top)
      ..arcToPoint(
        center.translate(radius * d, 0),
        radius: Radius.circular(radius * d),
      )
      ..close();
  }

  @override
  bool shouldRepaint(BrandMarkPainter oldDelegate) =>
      oldDelegate.ink != ink || oldDelegate.signal != signal;
}

/// The TeamTasks mark as a widget.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 48, this.brightness});

  /// Diameter of the dial.
  final double size;

  /// Brightness of the background behind the mark. Defaults to the theme's.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'TeamTasks',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: BrandMarkPainter.forBrightness(
          brightness ?? Theme.of(context).brightness,
        ),
      ),
    );
  }
}
