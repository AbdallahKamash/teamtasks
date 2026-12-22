import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  const child = SizedBox(key: Key('child'), height: 10, width: double.infinity);
  Rect rect(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('child')));

  testWidgets('applies the compact margin', (tester) async {
    await tester.pumpApp(const TTPage(child: child), size: TestSizes.phone);
    expect(rect(tester).left, AppSpace.x5);
    expect(rect(tester).right, TestSizes.phone.width - AppSpace.x5);
  });

  testWidgets('caps and centres a reading page on a wide screen', (
    tester,
  ) async {
    await tester.pumpApp(
      const TTPage(reading: true, padded: false, child: child),
      size: TestSizes.desktop,
    );
    expect(rect(tester).width, AppBreakpoints.readingMaxWidth);
    expect(rect(tester).center.dx, TestSizes.desktop.width / 2);
  });

  testWidgets('takes the height of its child inside a scroll view', (
    tester,
  ) async {
    await tester.pumpApp(
      const SingleChildScrollView(child: TTPage(child: child)),
    );
    expect(tester.getSize(find.byType(TTPage)).height, 10);
  });
}
