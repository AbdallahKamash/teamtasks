import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_grouping.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';
import 'package:teamtasks/ui/features/today/views/today_screen.dart';
import 'package:teamtasks/ui/features/today/views/widgets/today_numerals.dart';

import '../../../helpers/pump_app.dart';
import '../../../router/router_harness.dart';
import 'today_fixture.dart';

/// Tall enough to build every row.
const _tall = Size(412, 1600);

Future<void> _pump(
  WidgetTester tester,
  AsyncValue<TodayGroups> groups, {
  Size size = _tall,
  Locale locale = kEnglish,
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool canAddTasks = true,
  bool reducedMotion = false,
  bool settle = true,
}) => tester.pumpApp(
  const TodayScreen(),
  size: size,
  locale: locale,
  brightness: brightness,
  textScale: textScale,
  reducedMotion: reducedMotion,
  settle: settle,
  overrides: todayOverrides(groups, canAddTasks: canAddTasks),
);

AsyncValue<TodayGroups> _sample({bool arabic = false}) =>
    AsyncData(groupsOf(sampleTasks(arabic: arabic)));

List<(String, int?)> _headers(WidgetTester tester) => [
  for (final header in tester.widgetList<TTSectionHeader>(
    find.byType(TTSectionHeader),
  ))
    (header.title, header.count),
];

/// The figure above [caption].
Finder _figure(String caption) => find.descendant(
  of: find.ancestor(
    of: find.descendant(
      of: find.byType(TodayNumerals),
      matching: find.text(caption),
    ),
    matching: find.byType(Column),
  ),
  matching: find.textContaining(RegExp(r'^\d+$')),
);

void main() {
  testWidgets('groups in order, with their counts and rows', (tester) async {
    await _pump(tester, _sample());
    expect(_headers(tester), [
      ('Needs your review', 1),
      ('Returned to you', 1),
      ('Overdue', 2),
      ('Due today', 1),
      ('Upcoming', 1),
    ]);
    expect(
      tester.widgetList<TaskRow>(find.byType(TaskRow)).map((r) => r.task.id),
      ['review', 'returned', 'late1', 'late2', 'today', 'soon'],
    );
  });

  testWidgets('leaves out empty groups', (tester) async {
    await _pump(
      tester,
      AsyncData(groupsOf([todayTask('t', 'Order the cables')])),
    );
    expect(_headers(tester), [('Due today', 1)]);
  });

  testWidgets('writes the date out', (tester) async {
    await _pump(tester, _sample());
    expect(find.text('Tuesday, 22 December'), findsOneWidget);
  });

  testWidgets('writes the date out in Arabic with Western digits', (
    tester,
  ) async {
    await _pump(tester, _sample(arabic: true), locale: kArabic);
    expect(find.text('الثلاثاء، 22 ديسمبر'), findsOneWidget);
  });

  testWidgets('only the review section names who handed the task in', (
    tester,
  ) async {
    await _pump(tester, _sample());
    expect(
      find.descendant(
        of: find.byType(TaskRow),
        matching: find.byType(TTAvatar),
      ),
      findsOneWidget,
    );
    expect(
      find.semantics.byLabel(
        RegExp('Floor plan.*Submitted by Omar Nabil', dotAll: true),
      ),
      findsOne,
    );
  });

  group('numerals', () {
    testWidgets('show the counts, and overdue in signal', (tester) async {
      await _pump(tester, _sample());
      final colors = tester.element(find.byType(TodayScreen)).colors;
      Text figure(String caption) => tester.widget<Text>(_figure(caption));

      expect(figure('Overdue').data, '02');
      expect(figure('Due today').data, '01');
      expect(figure('To review').data, '01');
      expect(figure('Overdue').style!.color, colors.signalText);
      expect(figure('Due today').style!.color, colors.textPrimary);
      expect(figure('To review').style!.color, colors.textPrimary);
    });

    testWidgets('overdue is in ink at zero, and leads nowhere', (tester) async {
      await _pump(
        tester,
        AsyncData(groupsOf([todayTask('t', 'Order the cables')])),
      );
      final colors = tester.element(find.byType(TodayScreen)).colors;
      final figure = tester.widget<Text>(_figure('Overdue'));
      expect(figure.data, '00');
      expect(figure.style!.color, colors.textPrimary);
      expect(
        tester.getSemantics(find.bySemanticsLabel('None overdue')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
    });

    testWidgets('are buttons that say what they count', (tester) async {
      await _pump(tester, _sample());
      for (final label in ['2 overdue', '1 due today', '1 to review']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
          reason: label,
        );
      }
    });

    for (final reducedMotion in [false, true]) {
      testWidgets('scroll to their section past long ones '
          '(reduced motion: $reducedMotion)', (tester) async {
        await _pump(
          tester,
          size: TestSizes.phone,
          reducedMotion: reducedMotion,
          AsyncData(
            TodayGroups(
              awaitingMyReview: [
                for (var i = 0; i < 40; i++)
                  todayTask('r$i', i > 12 ? 'Long title $i ' * 8 : 'Task $i'),
              ],
              overdue: [
                for (var i = 0; i < 30; i++)
                  todayTask('o$i', 'Late $i', dueInDays: -1),
              ],
              dueToday: [
                for (var i = 0; i < 30; i++) todayTask('d$i', 'Now $i'),
              ],
            ),
          ),
        );
        await tester.tap(_figure('Due today'));
        await tester.pumpAndSettle();

        final header = find.widgetWithText(TTSectionHeader, 'Due today');
        // Right under the collapsed bar, with its first row below it.
        expect(tester.getTopLeft(header).dy, moreOrLessEquals(56, epsilon: 1));
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('d0'))).dy,
          moreOrLessEquals(tester.getBottomLeft(header).dy, epsilon: 1),
        );
      });
    }
  });

  testWidgets('nothing to do is all clear, with one action', (tester) async {
    await _pump(tester, const AsyncData(TodayGroups()), size: TestSizes.phone);
    expect(find.text('All clear'), findsOneWidget);
    expect(find.text('New task'), findsOneWidget);
    expect(find.byType(TTSectionHeader), findsNothing);
    await expectMeetsA11yGuidelines(tester);
  });

  testWidgets('all clear offers no task to those who may not add one', (
    tester,
  ) async {
    await _pump(tester, const AsyncData(TodayGroups()), canAddTasks: false);
    expect(find.byType(TTEmptyState), findsOneWidget);
    expect(find.text('New task'), findsNothing);
  });

  testWidgets('loading keeps everything in the place of the data', (
    tester,
  ) async {
    await _pump(tester, const AsyncLoading(), settle: false);
    expect(find.byType(TTSkeletonList), findsOneWidget);
    expect(find.semantics.byLabel(RegExp('overdue')), findsNothing);
    final caption = tester.getTopLeft(find.text('To review'));
    final row = tester.getTopLeft(find.byType(TTSkeletonRow).first);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester, _sample());
    expect(tester.getTopLeft(find.text('To review')), caption);
    expect(tester.getTopLeft(find.byType(TaskRow).first), row);
  });

  testWidgets('an error can be retried', (tester) async {
    final h = RouterHarness(user: TestUser());
    var loads = 0;
    Stream<List<TaskModel>> load() => ++loads == 1
        ? Stream.error(Exception('denied'))
        : Stream.value(const []);
    await h.pump(
      tester,
      overrides: [myOpenTasksProvider('w1').overrideWith((_) => load())],
    );
    await h.loadWorkspaces(tester);
    expect(find.byType(TTErrorState), findsOneWidget);
    expect(find.byType(TodayNumerals), findsNothing);

    await tester.tap(find.text('Try again'));
    await h.settle(tester);
    expect(loads, 2);
    expect(find.text('All clear'), findsOneWidget);
  });

  testWidgets('pulling down reads the tasks again, and says when it fails', (
    tester,
  ) async {
    final h = RouterHarness(user: TestUser());
    var loads = 0;
    Stream<List<TaskModel>> load() => ++loads == 1
        ? Stream.value(const [])
        : Stream.error(Exception('offline'));
    await h.pump(
      tester,
      overrides: [myOpenTasksProvider('w1').overrideWith((_) => load())],
    );
    await h.loadWorkspaces(tester);

    await tester.fling(find.text('All clear'), const Offset(0, 400), 1000);
    await h.settle(tester);
    await h.settle(tester);
    expect(loads, 2);
    expect(find.text('All clear'), findsOneWidget);
    expect(find.text('Could not load tasks'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await h.settle(tester);
  });

  testWidgets('a row opens its task', (tester) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(
      tester,
      overrides: [
        ...todayData(_sample()),
        taskProvider.overrideWith((_, _) => const Stream.empty()),
      ],
    );
    await h.loadWorkspaces(tester);
    await tester.tap(find.text('Update the supplier list'));
    await h.settle(tester);
    expect(h.location, '/tasks/returned');
  });

  for (final c in kThemeMatrix) {
    final arabic = c.locale == kArabic;
    testWidgets('fits a phone and is accessible: ${c.name}', (tester) async {
      await _pump(
        tester,
        _sample(arabic: arabic),
        size: TestSizes.phone,
        locale: c.locale,
        brightness: c.brightness,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('fits 360 dp at 200%: ${c.name}', (tester) async {
      // Three digits are the most the row of numerals has to take.
      final late = [
        for (var i = 0; i < 120; i++)
          todayTask('l$i', arabic ? 'تجديد' : 'Renew', dueInDays: -1),
      ];
      for (final groups in [
        groupsOf(sampleTasks(arabic: arabic)),
        TodayGroups(overdue: late, dueToday: late, awaitingMyReview: late),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await _pump(
          tester,
          AsyncData(groups),
          size: TestSizes.smallPhone,
          locale: c.locale,
          brightness: c.brightness,
          textScale: 2,
        );
        expectNoLayoutErrors(tester);
        final texts = find.descendant(
          of: find.byType(TodayNumerals),
          matching: find.byType(Text),
        );
        expect(texts, findsNWidgets(6));
        for (var i = 0; i < 6; i++) {
          final rect = tester.getRect(texts.at(i));
          expect(rect.left, greaterThanOrEqualTo(20 - 0.5));
          expect(rect.right, lessThanOrEqualTo(340 + 0.5));
        }
      }
    });
  }

  for (final locale in [kEnglish, kArabic]) {
    testWidgets('keeps to the page width from the start edge: $locale', (
      tester,
    ) async {
      await _pump(
        tester,
        _sample(),
        size: const Size(1700, 900),
        locale: locale,
      );
      final row = tester.getRect(find.byType(TaskRow).first);
      expect(row.width, AppBreakpoints.contentMaxWidth);
      expect(locale == kArabic ? 1700 - row.right : row.left, 0);
    });
  }
}
