import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_colors.dart';

/// WCAG 2.x relative luminance of an opaque colour.
double _luminance(Color c) {
  double linear(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('contrast matches the WCAG reference values', () {
    const white = Color(0xFFFFFFFF);
    expect(contrast(white, const Color(0xFF000000)), closeTo(21, 0.001));
    expect(contrast(white, white), 1);
    expect(contrast(white, const Color(0xFF767676)), closeTo(4.54, 0.01));
  });

  // The rules are "Contrast rules" in docs/design/IDENTITY.md.
  for (final (theme, c) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    group(theme, () {
      void atLeast(double min, String name, Color fg, Color bg) {
        test('$name is at least $min:1', () {
          expect(contrast(fg, bg), greaterThanOrEqualTo(min));
        });
      }

      final backgrounds = {
        'canvas': c.canvas,
        'surface': c.surface,
        'surfaceSunken': c.surfaceSunken,
      };
      final texts = {
        'textPrimary': c.textPrimary,
        'textSecondary': c.textSecondary,
        'textTertiary': c.textTertiary,
        'signalText': c.signalText,
        'positive': c.positive,
        'caution': c.caution,
      };
      for (final text in texts.entries) {
        for (final bg in backgrounds.entries) {
          atLeast(4.5, '${text.key} on ${bg.key}', text.value, bg.value);
        }
      }

      atLeast(4.5, 'signalText on its subtle', c.signalText, c.signalSubtle);
      atLeast(4.5, 'positive on its subtle', c.positive, c.positiveSubtle);
      atLeast(4.5, 'caution on its subtle', c.caution, c.cautionSubtle);
      atLeast(4.5, 'onSignal on signal', c.onSignal, c.signal);

      // Glyphs are drawn in ink, signal and (unfilled ticks) lineStrong.
      atLeast(3, 'lineStrong on canvas', c.lineStrong, c.canvas);
      atLeast(3, 'ink glyph on canvas', c.textPrimary, c.canvas);
      atLeast(3, 'signal glyph on canvas', c.signal, c.canvas);
    });
  }
}
