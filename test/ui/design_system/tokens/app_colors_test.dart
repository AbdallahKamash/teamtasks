import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_colors.dart';

void main() {
  test('lerp reaches both ends and blends between them', () {
    const a = AppColors.light;
    const b = AppColors.dark;
    expect(a.lerp(b, 0).canvas, a.canvas);
    expect(a.lerp(b, 1).canvas, b.canvas);
    expect(a.lerp(b, 1).scrim, b.scrim);
    expect(a.lerp(b, 0.5).signal, Color.lerp(a.signal, b.signal, 0.5));
    expect(a.lerp(null, 0.5), same(a));
  });

  testWidgets('context.colors falls back to the theme brightness', (
    tester,
  ) async {
    late AppColors colors;
    await tester.pumpWidget(
      Theme(
        data: ThemeData(brightness: Brightness.dark),
        child: Builder(
          builder: (context) {
            colors = context.colors;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(colors, same(AppColors.dark));
  });
}
