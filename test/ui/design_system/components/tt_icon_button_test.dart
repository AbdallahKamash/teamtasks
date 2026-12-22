import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  for (final m in kThemeMatrix) {
    testWidgets('renders every variant, ${m.name}', (tester) async {
      await tester.pumpApp(
        Wrap(
          children: [
            for (final variant in TTButtonVariant.values)
              for (final size in TTButtonSize.values)
                TTIconButton(
                  icon: AppIcons.edit,
                  label: m.locale == kArabic ? 'تعديل' : 'Edit',
                  variant: variant,
                  size: size,
                  onPressed: () {},
                ),
            const TTIconButton(
              icon: AppIcons.edit,
              label: 'Disabled',
              onPressed: null,
            ),
          ],
        ),
        locale: m.locale,
        brightness: m.brightness,
        textScale: 2,
        size: TestSizes.smallPhone,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('has a 48 dp target, a 20 dp icon and one label', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpApp(
      Center(
        child: TTIconButton(
          icon: AppIcons.edit,
          label: 'Edit',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(tester.getSize(find.byType(TTIconButton)), const Size(48, 48));
    expect(tester.getSize(find.byType(Icon)), const Size(20, 20));
    final node = tester.getSemantics(find.byType(TextButton));
    expect(
      node,
      isSemantics(
        label: 'Edit',
        tooltip: '',
        isButton: true,
        isEnabled: true,
        hasSelectedState: false,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byType(TTIconButton));
    expect(taps, 1);

    await tester.longPress(find.byType(TTIconButton));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('selected fills with ink and reports the state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      TTIconButton(
        icon: AppIcons.filter,
        label: 'Filter',
        selected: true,
        onPressed: () {},
      ),
    );
    final surface = tester.widget<Material>(
      find
          .descendant(
            of: find.byType(TTIconButton),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(surface.color, AppColors.light.textPrimary);
    expect(
      tester.getSemantics(find.byType(TextButton)),
      isSemantics(label: 'Filter', isButton: true, isSelected: true),
    );
    final iconContext = tester.element(find.byType(Icon));
    expect(IconTheme.of(iconContext).color, AppColors.light.canvas);
    handle.dispose();
  });
}
