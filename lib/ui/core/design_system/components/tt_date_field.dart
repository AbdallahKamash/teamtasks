import 'dart:async';

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A field that picks a day.
///
/// It opens [showTTDateChoices]. Dates are reported at local midnight.
class TTDateField extends StatelessWidget {
  const TTDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.placeholder,
    this.helper,
    this.errorText,
    this.clock = DateTime.now,
    this.showShortcuts = true,
  });

  final String label;
  final DateTime? value;

  /// Null disables the field. Receives null when "No date" is chosen.
  final ValueChanged<DateTime?>? onChanged;

  /// The first and last day that can be chosen, both included.
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// Shown without a value; "No date" when null.
  final String? placeholder;
  final String? helper;
  final String? errorText;

  /// Tells what day it is. Replaced in tests.
  final DateTime Function() clock;

  /// Whether today, tomorrow and next week are offered. They make no sense for
  /// a day in the past, such as a birth date.
  final bool showShortcuts;

  Future<void> _open(BuildContext context) async {
    final choice = await showTTDateChoices(
      context,
      title: label,
      value: value,
      firstDate: firstDate,
      lastDate: lastDate,
      showShortcuts: showShortcuts,
      clock: clock,
    );
    if (choice != null && context.mounted) onChanged?.call(choice.date);
  }

  @override
  Widget build(BuildContext context) {
    return TTFieldTrigger(
      label: label,
      valueText: value == null
          ? null
          : _format(context, DateFormat.yMMMEd).format(value!),
      placeholder: placeholder ?? context.l10n.dsInputNoDate,
      helper: helper,
      errorText: errorText,
      trailingIcon: AppIcons.calendar,
      onTap: onChanged == null ? null : () => unawaited(_open(context)),
    );
  }
}

/// What [showTTDateChoices] was answered with: a day, or null for "No date".
@immutable
class TTDateChoice {
  const TTDateChoice(this.date);

  /// At local midnight.
  final DateTime? date;
}

final DateTime _earliest = DateTime(1900);
final DateTime _latest = DateTime(2100, 12, 31);

DateTime _day(DateTime date, [int offset = 0]) =>
    DateTime(date.year, date.month, date.day + offset);

/// Month and day names follow the locale; digits are Western in both
/// languages, like every other number in the app.
DateFormat _format(
  BuildContext context,
  DateFormat Function(String locale) skeleton,
) =>
    skeleton(Localizations.localeOf(context).toString())
      ..useNativeDigits = false;

/// Asks for a day. Null when dismissed.
///
/// It opens a short list — today, tomorrow, next week (seven days from now),
/// no date — whose last entry opens the platform date picker. The first three
/// are left out without [showShortcuts], "No date" without [allowNone]; without
/// both, the date picker opens at once.
///
/// The list hangs from the widget that [context] belongs to where there is room
/// for a popover. [title] names it; "Pick a date" when null. [firstDate] and
/// [lastDate] are included. [clock] tells what day it is.
Future<TTDateChoice?> showTTDateChoices(
  BuildContext context, {
  String? title,
  DateTime? value,
  DateTime? firstDate,
  DateTime? lastDate,
  bool showShortcuts = true,
  bool allowNone = true,
  DateTime Function()? clock,
}) async {
  final today = _day((clock ?? DateTime.now)());
  final first = _day(firstDate ?? _earliest);
  final last = _day(lastDate ?? _latest);
  final current = value == null ? null : _day(value);

  if (showShortcuts || allowNone) {
    final picked = await showTTPicker<({TTDateChoice? choice})>(
      context: context,
      title: title ?? context.l10n.dsInputPickDate,
      builder: (context, title) {
        final l10n = context.l10n;
        final format = _format(context, DateFormat.MMMEd);
        void choose(DateTime? day) =>
            Navigator.pop(context, (choice: TTDateChoice(day)));

        Widget quick(String label, int days) {
          final day = _day(today, days);
          return TTOptionRow(
            label: label,
            trailingText: format.format(day),
            selected: day == current,
            onTap: day.isBefore(first) || day.isAfter(last)
                ? null
                : () => choose(day),
          );
        }

        final rows = [
          if (showShortcuts) ...[
            quick(l10n.dsInputToday, 0),
            quick(l10n.dsInputTomorrow, 1),
            quick(l10n.dsInputNextWeek, 7),
          ],
          if (allowNone)
            TTOptionRow(
              label: l10n.dsInputNoDate,
              selected: current == null,
              onTap: () => choose(null),
            ),
          TTOptionRow(
            label: l10n.dsInputPickDate,
            leading: Icon(
              AppIcons.calendar,
              size: AppIconSizes.md,
              color: context.colors.textPrimary,
            ),
            onTap: () => Navigator.pop(context, (choice: null)),
          ),
        ];
        return TTPickerBody(
          title: title,
          itemCount: rows.length,
          itemBuilder: (_, index) => rows[index],
        );
      },
    );
    if (picked == null || picked.choice != null) return picked?.choice;
    if (!context.mounted) return null;
  }

  final initial = current ?? today;
  final date = await showDatePicker(
    context: context,
    initialDate: initial.isBefore(first)
        ? first
        : (initial.isAfter(last) ? last : initial),
    firstDate: first,
    lastDate: last,
    currentDate: today,
  );
  return date == null ? null : TTDateChoice(_day(date));
}
