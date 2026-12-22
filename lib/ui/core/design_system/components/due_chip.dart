import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/services/due_date.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// When a task is due, in words: "Today", "Mon 12", "3 d overdue".
///
/// Overdue is signal-coloured with a clock and always says so in words. Shows
/// nothing when there is no due date.
class DueChip extends StatelessWidget {
  const DueChip({
    super.key,
    required this.dueAt,
    required this.now,
    this.completed = false,
    this.dense = false,
  });

  final DateTime? dueAt;

  /// The moment to describe [dueAt] from.
  final DateTime now;

  /// A completed task is never overdue and never highlighted.
  final bool completed;

  /// Uses the smaller caption style, for the meta line of a row.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final due = DueDescriptor.of(dueAt, now, completed: completed);
    if (due == null) return const SizedBox.shrink();

    final colors = context.colors;
    final l10n = context.l10n;
    final urgency = urgencyOf(dueAt, now, completed: completed);
    final color = switch (urgency) {
      DueUrgency.overdue => colors.signalText,
      DueUrgency.today => colors.caution,
      _ => colors.textSecondary,
    };
    final style = dense ? context.type.caption : context.type.label;
    final text = _visible(due, l10n);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.x1,
      children: [
        if (urgency == DueUrgency.overdue)
          Icon(
            AppIcons.clock,
            size: AppIconSizes.sm,
            color: color,
            applyTextScaling: true,
          ),
        Flexible(
          child: Text(
            text,
            semanticsLabel: switch (due) {
              Overdue(days: 0) => text,
              Overdue(:final days) => l10n.dsDataOverdueDaysSpoken(days),
              _ => l10n.dsDataDueSpoken(text),
            },
            style: style.tabular.copyWith(color: color),
          ),
        ),
      ],
    );
  }

  String _visible(DueDescriptor due, AppLocalizations l10n) {
    final locale = l10n.localeName;
    return switch (due) {
      Overdue(days: 0) => l10n.dsDataOverdueToday,
      Overdue(:final days) => l10n.dsDataOverdueDays(days),
      DueToday() => l10n.dsDataDueToday,
      DueTomorrow() => l10n.dsDataDueTomorrow,
      DueOnWeekday() => _format(DateFormat('EEE d', locale), dueAt!.toLocal()),
      DueOnDate(:final date) => _format(
        date.year == now.toLocal().year
            ? DateFormat.MMMd(locale)
            : DateFormat.yMMMd(locale),
        date,
      ),
    };
  }

  /// The app writes every number in Western digits, in Arabic too.
  static String _format(DateFormat format, DateTime date) =>
      (format..useNativeDigits = false).format(date);
}
