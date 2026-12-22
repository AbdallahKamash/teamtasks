import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('renders: ${c.name}', (tester) async {
      await tester.pumpApp(
        const Column(
          children: [
            WorkspacePlate(name: 'Studio', color: Colors.teal),
            WorkspacePlate(name: 'مكتب', color: Colors.yellow, size: 40),
            WorkspacePlate(name: '', color: Colors.purple, size: 28),
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
      );
      expectNoLayoutErrors(tester);
      expect(find.text('S'), findsOneWidget);
      expect(find.text('م'), findsOneWidget);
    });
  }

  test('the letter is ink or paper, whichever reads better', () {
    final ink = AppColors.light.textPrimary;
    final paper = AppColors.light.canvas;
    expect(WorkspacePlate.foregroundFor(const Color(0xFFFFEB3B)), ink);
    expect(WorkspacePlate.foregroundFor(const Color(0xFF4A148C)), paper);
    expect(WorkspacePlate.foregroundFor(const Color(0x00000000)), paper);

    double contrast(Color a, Color b) {
      final values = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (values[1] + 0.05) / (values[0] + 0.05);
    }

    // The letter is large text, which needs 3:1. Mid greys are the worst case.
    for (var v = 0; v < 256; v += 5) {
      final plate = Color.fromARGB(255, v, v, v);
      expect(
        contrast(WorkspacePlate.foregroundFor(plate), plate),
        greaterThan(4),
      );
    }
  });

  testWidgets('is square with the control radius, named for its workspace', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      const Center(
        child: WorkspacePlate(name: 'Studio', color: Colors.teal),
      ),
    );
    expect(tester.getSize(find.byType(WorkspacePlate)), const Size.square(32));
    expect(
      tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
      AppShape.controlRadius,
    );
    expect(find.bySemanticsLabel('Studio'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('falls back to the letter when the logo fails', (tester) async {
    await tester.pumpApp(
      const WorkspacePlate(
        name: 'Studio',
        color: Colors.teal,
        logoUrl: 'https://example.com/logo.png',
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();
    expect(find.text('S'), findsOneWidget);
    expectNoLayoutErrors(tester);
  });
}
