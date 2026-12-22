/// Due dates as people read them. Everything here counts local calendar days,
/// so 23:59 and 00:01 are a day apart even though two minutes separate them.
library;

/// Local calendar days from [from] to [to]; negative when [to] is earlier.
///
/// The local dates are compared as UTC midnights, because the local midnights
/// around a daylight-saving change are 23 or 25 hours apart.
int calendarDaysBetween(DateTime from, DateTime to) {
  final a = from.toLocal();
  final b = to.toLocal();
  return DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}

/// What to say about a due date. The interface turns it into words.
sealed class DueDescriptor {
  const DueDescriptor();

  /// Describes [dueAt] as seen at [now], or null when there is no due date.
  ///
  /// A [completed] task is never [Overdue]: a past day is described by its
  /// date, and earlier today is still [DueToday].
  static DueDescriptor? of(
    DateTime? dueAt,
    DateTime now, {
    bool completed = false,
  }) {
    if (dueAt == null) return null;
    final days = calendarDaysBetween(now, dueAt);
    if (!completed && dueAt.isBefore(now)) return Overdue(-days);
    return switch (days) {
      0 => const DueToday(),
      1 => const DueTomorrow(),
      >= 2 && <= 6 => DueOnWeekday(dueAt.toLocal().weekday),
      _ => DueOnDate(dueAt.toLocal()),
    };
  }
}

/// Due [days] calendar days ago; 0 means earlier today.
final class Overdue extends DueDescriptor {
  const Overdue(this.days);

  final int days;

  @override
  bool operator ==(Object other) => other is Overdue && other.days == days;

  @override
  int get hashCode => Object.hash(Overdue, days);

  @override
  String toString() => 'Overdue($days)';
}

/// Due today.
final class DueToday extends DueDescriptor {
  const DueToday();

  @override
  bool operator ==(Object other) => other is DueToday;

  @override
  int get hashCode => (DueToday).hashCode;

  @override
  String toString() => 'DueToday()';
}

/// Due tomorrow.
final class DueTomorrow extends DueDescriptor {
  const DueTomorrow();

  @override
  bool operator ==(Object other) => other is DueTomorrow;

  @override
  int get hashCode => (DueTomorrow).hashCode;

  @override
  String toString() => 'DueTomorrow()';
}

/// Due two to six days ahead, on [weekday] (a [DateTime.weekday] value).
final class DueOnWeekday extends DueDescriptor {
  const DueOnWeekday(this.weekday);

  final int weekday;

  @override
  bool operator ==(Object other) =>
      other is DueOnWeekday && other.weekday == weekday;

  @override
  int get hashCode => Object.hash(DueOnWeekday, weekday);

  @override
  String toString() => 'DueOnWeekday($weekday)';
}

/// Due on [date], in local time: a week or more ahead, or in the past for a
/// completed task.
final class DueOnDate extends DueDescriptor {
  const DueOnDate(this.date);

  final DateTime date;

  @override
  bool operator ==(Object other) => other is DueOnDate && other.date == date;

  @override
  int get hashCode => Object.hash(DueOnDate, date);

  @override
  String toString() => 'DueOnDate($date)';
}

/// How much attention a due date deserves.
enum DueUrgency {
  overdue,
  today,

  /// Tomorrow or the day after.
  soon,
  later,
}

/// The urgency of [dueAt] at [now], or null when there is no due date.
///
/// A [completed] task needs no attention, so it is always [DueUrgency.later].
DueUrgency? urgencyOf(DateTime? dueAt, DateTime now, {bool completed = false}) {
  if (dueAt == null) return null;
  if (completed) return DueUrgency.later;
  if (dueAt.isBefore(now)) return DueUrgency.overdue;
  return switch (calendarDaysBetween(now, dueAt)) {
    0 => DueUrgency.today,
    <= 2 => DueUrgency.soon,
    _ => DueUrgency.later,
  };
}
