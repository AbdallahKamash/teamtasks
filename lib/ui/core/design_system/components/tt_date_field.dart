import 'dart:async';

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A field that picks a day.
///
/// It opens a short list — today, tomorrow, next week (seven days from now),
/// no date — whose last entry opens the platform date picker. Dates are
/// reported at local midnight.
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

  static final DateTime _earliest = DateTime(1900);
  static final DateTime _latest = DateTime(2100, 12, 31);

  static DateTime _day(DateTime date, [int offset = 0]) =>
      DateTime(date.year, date.month, date.day + offset);

  DateTime get _first => _day(firstDate ?? _earliest);
  DateTime get _last => _day(lastDate ?? _latest);

  bool _allowed(DateTime day) => !day.isBefore(_first) && !day.isAfter(_last);

  Future<void> _open(BuildContext context) async {
    final today = _day(clock());
    final picked = await showTTPicker<_Choice>(
      context: context,
      title: label,
      builder: (context, title) => _choices(context, title, today),
    );
    if (picked == null || !context.mounted) return;
    if (!picked.openPicker) {
      onChanged?.call(picked.date);
      return;
    }

    final initial = _day(value ?? today);
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(_first)
          ? _first
          : (initial.isAfter(_last) ? _last : initial),
      firstDate: _first,
      lastDate: _last,
      currentDate: today,
    );
    if (date != null && context.mounted) onChanged?.call(_day(date));
  }

  Widget _choices(BuildContext context, String? title, DateTime today) {
    final l10n = context.l10n;
    final format = _format(context, DateFormat.MMMEd);
    final current = value == null ? null : _day(value!);

    Widget quick(String label, int days) {
      final day = _day(today, days);
      return TTOptionRow(
        label: label,
        trailingText: format.format(day),
        selected: day == current,
        onTap: _allowed(day)
            ? () => Navigator.pop(context, _Choice.date(day))
            : null,
      );
    }

    final rows = [
      quick(l10n.dsInputToday, 0),
      quick(l10n.dsInputTomorrow, 1),
      quick(l10n.dsInputNextWeek, 7),
      TTOptionRow(
        label: l10n.dsInputNoDate,
        selected: current == null,
        onTap: () => Navigator.pop(context, const _Choice.date(null)),
      ),
      TTOptionRow(
        label: l10n.dsInputPickDate,
        leading: Icon(
          AppIcons.calendar,
          size: AppIconSizes.md,
          color: context.colors.textPrimary,
        ),
        onTap: () => Navigator.pop(context, const _Choice.picker()),
      ),
    ];
    return TTPickerBody(
      title: title,
      itemCount: rows.length,
      itemBuilder: (_, index) => rows[index],
    );
  }

  /// Month and day names follow the locale; digits are Western in both
  /// languages, like every other number in the app.
  static DateFormat _format(
    BuildContext context,
    DateFormat Function(String locale) skeleton,
  ) =>
      skeleton(Localizations.localeOf(context).toString())
        ..useNativeDigits = false;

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

/// What was chosen in the short list: a day, no day, or the full picker.
class _Choice {
  const _Choice.date(this.date) : openPicker = false;
  const _Choice.picker() : date = null, openPicker = true;

  final DateTime? date;
  final bool openPicker;
}
