import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_breakpoints.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_motion.dart';

Future<BuildContext> _contextWith(
  WidgetTester tester,
  MediaQueryData data,
) async {
  late BuildContext context;
  await tester.pumpWidget(
    MediaQuery(
      data: data,
      child: Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    ),
  );
  return context;
}

void main() {
  testWidgets('window classes and margins change at the breakpoints', (
    tester,
  ) async {
    for (final (width, windowClass, margin) in [
      (599.0, WindowClass.compact, 20.0),
      (600.0, WindowClass.medium, 24.0),
      (839.0, WindowClass.medium, 24.0),
      (840.0, WindowClass.expanded, 32.0),
      (1199.0, WindowClass.expanded, 32.0),
      (1200.0, WindowClass.large, 32.0),
    ]) {
      final context = await _contextWith(
        tester,
        MediaQueryData(size: Size(width, 800)),
      );
      expect(context.windowClass, windowClass, reason: '$width');
      expect(AppBreakpoints.margin(context), margin, reason: '$width');
    }
  });

  testWidgets('motion runs in full by default', (tester) async {
    final context = await _contextWith(tester, const MediaQueryData());
    expect(AppMotion.reduced(context), isFalse);
    expect(AppMotion.resolve(context, AppMotion.slow), AppMotion.slow);
  });

  testWidgets('either platform flag reduces motion', (tester) async {
    for (final data in const [
      MediaQueryData(disableAnimations: true),
      MediaQueryData(reduceMotion: true),
    ]) {
      final context = await _contextWith(tester, data);
      expect(AppMotion.reduced(context), isTrue);
      expect(AppMotion.resolve(context, AppMotion.slow), AppMotion.fast);
      expect(AppMotion.resolve(context, AppMotion.base), AppMotion.fast);
      expect(AppMotion.resolve(context, AppMotion.fast), Duration.zero);
    }
  });
}
