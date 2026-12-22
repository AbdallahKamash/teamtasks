import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/services/due_date.dart';

import 'fixtures.dart';

void main() {
  group('calendarDaysBetween', () {
    test('counts dates, not hours', () {
      final late = DateTime(2026, 6, 10, 23, 59);
      final early = DateTime(2026, 6, 11, 0, 1);
      expect(calendarDaysBetween(late, early), 1);
      expect(calendarDaysBetween(early, late), -1);
      expect(calendarDaysBetween(DateTime(2026, 6, 10), late), 0);
      expect(calendarDaysBetween(DateTime(2027, 12, 31), DateTime(2028)), 1);
    });

    test('uses the local date of a UTC time', () {
      final local = DateTime(2026, 6, 11, 0, 1);
      expect(calendarDaysBetween(now, local.toUtc()), 1);
      expect(calendarDaysBetween(now.toUtc(), local), 1);
      final lateLocal = DateTime(2026, 6, 10, 23, 59);
      expect(calendarDaysBetween(now, lateLocal.toUtc()), 0);
    });

    // Runs over the clock changes of whatever zone the machine is in. In a
    // zone without any, run with TZ=America/New_York to exercise it.
    test('a day with a clock change is still one day', () {
      var changes = 0;
      for (
        var day = DateTime(2010);
        day.year < 2028;
        day = DateTime(day.year, day.month, day.day + 1)
      ) {
        final next = DateTime(day.year, day.month, day.day + 1);
        if (day.timeZoneOffset != next.timeZoneOffset) changes++;
        expect(calendarDaysBetween(day, next), 1, reason: '$day');
        expect(calendarDaysBetween(next, day), -1, reason: '$day');
      }
      if (changes == 0) markTestSkipped('this time zone has no clock changes');
    });
  });

  group('DueDescriptor.of', () {
    test('is null without a due date', () {
      expect(DueDescriptor.of(null, now), isNull);
    });

    final cases = <String, (DateTime, DueDescriptor)>{
      'earlier today': (DateTime(2026, 6, 10, 14, 59), const Overdue(0)),
      'last night': (DateTime(2026, 6, 9, 23, 59), const Overdue(1)),
      'ten days ago': (DateTime(2026, 5, 31, 18), const Overdue(10)),
      'this very moment': (now, const DueToday()),
      'late tonight': (DateTime(2026, 6, 10, 23, 59), const DueToday()),
      'just after midnight': (DateTime(2026, 6, 11, 0, 1), const DueTomorrow()),
      'tomorrow night': (DateTime(2026, 6, 11, 23, 59), const DueTomorrow()),
      'in 2 days': (DateTime(2026, 6, 12), const DueOnWeekday(DateTime.friday)),
      'in 6 days': (
        DateTime(2026, 6, 16, 23, 59),
        const DueOnWeekday(DateTime.tuesday),
      ),
      'in 7 days': (DateTime(2026, 6, 17), DueOnDate(DateTime(2026, 6, 17))),
    };
    for (final MapEntry(key: name, value: (dueAt, expected)) in cases.entries) {
      test('$name is $expected', () {
        expect(DueDescriptor.of(dueAt, now), expected);
        expect(DueDescriptor.of(dueAt.toUtc(), now), expected);
      });
    }

    test('two minutes across midnight', () {
      final before = DateTime(2026, 6, 10, 23, 59);
      final after = DateTime(2026, 6, 11, 0, 1);
      expect(DueDescriptor.of(after, before), const DueTomorrow());
      expect(DueDescriptor.of(before, after), const Overdue(1));
    });

    test('a completed task is never overdue', () {
      final lastWeek = DateTime(2026, 6, 3, 9);
      expect(
        DueDescriptor.of(lastWeek, now, completed: true),
        DueOnDate(lastWeek),
      );
      expect(
        DueDescriptor.of(DateTime(2026, 6, 10, 9), now, completed: true),
        const DueToday(),
      );
    });
  });

  group('urgencyOf', () {
    final cases = <DateTime?, DueUrgency?>{
      null: null,
      DateTime(2026, 6, 10, 14, 59): DueUrgency.overdue,
      now: DueUrgency.today,
      DateTime(2026, 6, 10, 23, 59): DueUrgency.today,
      DateTime(2026, 6, 11, 0, 1): DueUrgency.soon,
      DateTime(2026, 6, 12, 23, 59): DueUrgency.soon,
      DateTime(2026, 6, 13): DueUrgency.later,
    };
    for (final MapEntry(key: dueAt, value: expected) in cases.entries) {
      test(
        '$dueAt is $expected',
        () => expect(urgencyOf(dueAt, now), expected),
      );
    }

    test('a completed task is never pressing', () {
      expect(
        urgencyOf(DateTime(2026, 6, 3), now, completed: true),
        DueUrgency.later,
      );
      expect(urgencyOf(now, now, completed: true), DueUrgency.later);
      expect(urgencyOf(null, now, completed: true), isNull);
    });
  });
}
