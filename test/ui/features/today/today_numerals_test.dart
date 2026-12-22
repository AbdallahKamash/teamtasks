import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/features/today/views/widgets/today_numerals.dart';

import '../../../helpers/pump_app.dart';

/// Where [node] is on the screen, in logical pixels.
Rect _globalRect(SemanticsNode node, double pixelRatio) {
  var rect = node.rect;
  for (SemanticsNode? n = node; n != null; n = n.parent) {
    final transform = n.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  return Rect.fromLTRB(
    rect.left / pixelRatio,
    rect.top / pixelRatio,
    rect.right / pixelRatio,
    rect.bottom / pixelRatio,
  );
}

void main() {
  for (final locale in [kEnglish, kArabic]) {
    testWidgets('a screen reader finds each numeral where it is drawn '
        '(${locale.languageCode})', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Scaffold(
          body: TodayNumerals(
            numerals: [
              for (final label in [
                'None overdue',
                '1 due today',
                '3 to review',
              ])
                TodayNumeral(
                  count: 1,
                  caption: label,
                  semanticLabel: label,
                  onTap: () {},
                ),
            ],
          ),
        ),
        locale: locale,
      );

      for (final label in ['None overdue', '1 due today', '3 to review']) {
        final finder = find.bySemanticsLabel(label);
        final drawn = tester.getRect(finder);
        final spoken = _globalRect(
          tester.getSemantics(finder),
          tester.view.devicePixelRatio,
        );
        expect(
          (spoken.left - drawn.left).abs() < 1 &&
              (spoken.right - drawn.right).abs() < 1,
          isTrue,
          reason: '$label is drawn at $drawn and spoken at $spoken',
        );
      }
      handle.dispose();
    });
  }
}
