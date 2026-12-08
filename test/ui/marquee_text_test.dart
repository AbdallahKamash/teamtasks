import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/widgets/marquee_text.dart';

void main() {
  group('MarqueeText', () {
    testWidgets('short text renders once without scrolling', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SizedBox(
                width: 300,
                child: MarqueeText(
                  text: 'فريق العمل',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('فريق العمل'), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsNothing);
    });

    testWidgets('long text respects disableAnimations and stops scrolling', (
      tester,
    ) async {
      const longText =
          'مساحة عمل طويلة جداً تتجاوز العرض المتاح بكثير لاختبار تقليل الحركة';
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SizedBox(
                width: 120,
                child: MarqueeText(
                  text: longText,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text(longText), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsNothing);
    });

    testWidgets('long text disposes cleanly while pause timer may be active', (
      tester,
    ) async {
      const longText =
          'مساحة عمل طويلة جداً تتجاوز العرض المتاح بكثير لاختبار الإلغاء الآمن';
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SizedBox(
                width: 120,
                child: MarqueeText(
                  text: longText,
                  style: TextStyle(fontSize: 16),
                  scrollDuration: Duration(milliseconds: 50),
                  pauseDuration: Duration(seconds: 10),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      // Unmount while pause timer is pending; must not leave active timers.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
