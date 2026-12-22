import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/review_chain.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

const _english = [
  ChainStop(
    label: 'Assigned',
    person: 'Omar Haddad',
    glyphStatus: TaskStatus.assigned,
  ),
  ChainStop(
    label: 'Submitted',
    person: 'Lina',
    glyphStatus: TaskStatus.submittedForReview,
  ),
  ChainStop(
    label: 'Reviewed',
    person: 'Sami',
    glyphStatus: TaskStatus.underReview,
  ),
  ChainStop(label: 'Completed', glyphStatus: TaskStatus.completed),
];

const _arabic = [
  ChainStop(
    label: 'مُعينة',
    person: 'عبد الرحمن الأحمدي',
    glyphStatus: TaskStatus.assigned,
  ),
  ChainStop(
    label: 'قيد المراجعة',
    person: 'لينا',
    glyphStatus: TaskStatus.submittedForReview,
  ),
  ChainStop(
    label: 'قيد التدقيق',
    person: 'سامي',
    glyphStatus: TaskStatus.underReview,
  ),
  ChainStop(label: 'مكتملة', glyphStatus: TaskStatus.completed),
];

Widget _page(Widget child) => Align(
  alignment: AlignmentDirectional.topStart,
  child: Padding(padding: const EdgeInsets.all(AppSpace.x5), child: child),
);

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('four stops fit a small phone: ${c.name}', (tester) async {
      await tester.pumpApp(
        _page(
          ReviewChain(
            stops: c.locale == kArabic ? _arabic : _english,
            currentIndex: 1,
          ),
        ),
        locale: c.locale,
        brightness: c.brightness,
        size: TestSizes.smallPhone,
      );
      expectNoLayoutErrors(tester);
      expect(find.byType(SingleChildScrollView), findsNothing);
    });

    testWidgets('scrolls to the current stop at 200% text: ${c.name}', (
      tester,
    ) async {
      final stops = c.locale == kArabic ? _arabic : _english;
      Future<void> pump(int index) => tester.pumpApp(
        _page(ReviewChain(stops: stops, currentIndex: index)),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
        size: TestSizes.smallPhone,
      );

      for (final index in [3, 0, 2]) {
        await pump(index);
        expectNoLayoutErrors(tester);
        final label = tester.getRect(find.text(stops[index].label));
        expect(label.left, greaterThanOrEqualTo(AppSpace.x5 - 0.5));
        expect(label.right, lessThanOrEqualTo(360 - AppSpace.x5 + 0.5));
      }
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  }

  testWidgets('draws earlier stops completed and later ones empty', (
    tester,
  ) async {
    await tester.pumpApp(
      _page(const ReviewChain(stops: _english, currentIndex: 1)),
    );
    final glyphs = tester.widgetList<StatusGlyph>(find.byType(StatusGlyph));
    expect(glyphs.map((glyph) => glyph.status), [
      TaskStatus.completed,
      TaskStatus.submittedForReview,
      TaskStatus.assigned,
      TaskStatus.assigned,
    ]);
    TextStyle styleOf(String text) =>
        tester.widget<Text>(find.text(text)).style!;
    expect(styleOf('Submitted').fontWeight, FontWeight.w600);
    expect(styleOf('Reviewed').color, AppColors.light.textTertiary);
  });

  testWidgets('runs in reading order', (tester) async {
    double x(String text) => tester.getCenter(find.text(text)).dx;

    await tester.pumpApp(
      _page(const ReviewChain(stops: _english, currentIndex: 0)),
    );
    expect(x('Assigned'), lessThan(x('Completed')));
    await tester.pumpApp(
      _page(const ReviewChain(stops: _arabic, currentIndex: 0)),
      locale: kArabic,
    );
    expect(x('مُعينة'), greaterThan(x('مكتملة')));
  });

  testWidgets('is summed up in one sentence', (tester) async {
    final handle = tester.ensureSemantics();
    Future<void> expectSummary(
      List<ChainStop> stops,
      int index,
      String summary, {
      Locale locale = kEnglish,
    }) async {
      await tester.pumpApp(
        _page(ReviewChain(stops: stops, currentIndex: index)),
        locale: locale,
      );
      expect(find.bySemanticsLabel(summary), findsOneWidget);
      expect(find.bySemanticsLabel(stops[index].label), findsNothing);
    }

    await expectSummary(
      _english,
      1,
      'Step 2 of 4: Submitted, waiting for Lina',
    );
    await expectSummary(_english, 3, 'Step 4 of 4: Completed');
    await expectSummary(
      const [
        ChainStop(
          label: 'Approved',
          person: 'Lina',
          glyphStatus: TaskStatus.completed,
        ),
      ],
      0,
      'Step 1 of 1: Approved, Lina',
    );
    await expectSummary(
      _arabic,
      1,
      'الخطوة 2 من 4: قيد المراجعة، بانتظار لينا',
      locale: kArabic,
    );
    handle.dispose();
  });
}
