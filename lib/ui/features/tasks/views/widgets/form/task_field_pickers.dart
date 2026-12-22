import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/services/due_date.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// How a member is called in the task form.
String memberName(BuildContext context, WorkspaceMemberModel member) {
  for (final name in [member.displayName, member.email]) {
    if (name.trim().isNotEmpty) return name.trim();
  }
  return context.l10n.memberFallback;
}

/// The people a task may go to, with their role under the name.
List<TTOption<String>> assigneeOptions(
  BuildContext context,
  WorkspaceContext workspace,
  List<WorkspaceMemberModel> members,
) => [
  for (final member in members)
    TTOption(
      value: member.uid,
      label: member.uid == workspace.uid
          ? context.l10n.taskAssigneeSelfSuffix(memberName(context, member))
          : memberName(context, member),
      subtitle:
          workspace.workspace.roles?[member.roleId] ?? context.l10n.noRole,
      // Outlined, or it would melt into the field, which has the same fill.
      leading: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: context.colors.lineStrong),
        ),
        child: TTAvatar(
          name: memberName(context, member),
          imageUrl: member.pfp,
          size: AppIconSizes.lg,
        ),
      ),
    ),
];

List<TTOption<TaskPriority>> priorityOptions(BuildContext context) => [
  for (final priority in TaskPriority.values)
    TTOption(
      value: priority,
      label: priority.localizedLabel(context.l10n),
      leading: PriorityMark(priority: priority),
    ),
];

/// A chip that shows one value of the task and opens a picker for it.
///
/// [onTap] receives the chip's own context, which a popover hangs from.
class TaskValueChip extends StatelessWidget {
  const TaskValueChip({
    super.key,
    required this.field,
    required this.value,
    required this.leading,
    required this.onTap,
  });

  static const double _height = 32;
  static const double _maxLabelWidth = 160;

  /// What the value is, for screen readers.
  final String field;
  final String value;
  final Widget leading;

  /// Null disables the chip.
  final ValueChanged<BuildContext>? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onTap != null;
    return TextButton(
      onPressed: withSelectionHaptic(enabled ? () => onTap!(context) : null),
      clipBehavior: Clip.none,
      style:
          ttButtonStyle(
            context,
            variant: TTButtonVariant.secondary,
            enabled: enabled,
            minimumSize: const Size(_height, _height),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.x3,
              vertical: AppSpace.x1,
            ),
          ).copyWith(
            backgroundColor: WidgetStatePropertyAll(colors.surfaceSunken),
            textStyle: WidgetStatePropertyAll(context.type.label),
          ),
      child: Semantics(
        label: context.l10n.tfmFieldValue(field, value),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading,
              const SizedBox(width: AppSpace.x2),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.textScalerOf(
                    context,
                  ).scale(_maxLabelWidth),
                ),
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Picks one of [options] from a chip. Null when dismissed.
Future<T?> showOptionPicker<T extends Object>(
  BuildContext context, {
  required String title,
  required List<TTOption<T>> options,
  required T? value,
}) => showTTPicker<T>(
  context: context,
  title: title,
  builder: (context, title) =>
      _OptionPicker<T>(title: title, options: options, value: value),
);

class _OptionPicker<T extends Object> extends StatefulWidget {
  const _OptionPicker({
    required this.title,
    required this.options,
    required this.value,
  });

  final String? title;
  final List<TTOption<T>> options;
  final T? value;

  @override
  State<_OptionPicker<T>> createState() => _OptionPickerState<T>();
}

class _OptionPickerState<T extends Object> extends State<_OptionPicker<T>> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _search.text.trim().toLowerCase();
    final options = [
      for (final option in widget.options)
        if (query.isEmpty ||
            option.label.toLowerCase().contains(query) ||
            (option.subtitle?.toLowerCase().contains(query) ?? false))
          option,
    ];
    return TTPickerBody(
      title: widget.title,
      header: widget.options.length > TTSelect.searchThreshold
          ? TTTextField(
              label: l10n.dsInputSearch,
              showLabel: false,
              hint: l10n.dsInputSearch,
              controller: _search,
              textInputAction: TextInputAction.search,
              prefix: const Icon(AppIcons.search),
              suffix: query.isEmpty
                  ? null
                  : TTIconButton(
                      icon: AppIcons.close,
                      label: l10n.searchClearTooltip,
                      onPressed: _search.clear,
                    ),
            )
          : null,
      itemCount: options.isEmpty ? 1 : options.length,
      itemBuilder: (context, index) {
        if (options.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.x5,
              vertical: AppSpace.x4,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(l10n.dsInputNoResults, style: context.type.body),
            ),
          );
        }
        final option = options[index];
        return TTOptionRow(
          label: option.label,
          subtitle: option.subtitle,
          leading: option.leading,
          selected: option.value == widget.value,
          onTap: () => Navigator.pop(context, option.value),
        );
      },
    );
  }
}

DateFormat _dayFormat(BuildContext context) =>
    DateFormat.MMMEd(Localizations.localeOf(context).toString())
      ..useNativeDigits = false;

/// A due date in as few words as possible: "Today", "Fri, May 8", "No date".
String dueLabel(BuildContext context, DateTime? dueAt, DateTime now) {
  final l10n = context.l10n;
  if (dueAt == null) return l10n.dsInputNoDate;
  return switch (calendarDaysBetween(now, dueAt)) {
    0 => l10n.dsInputToday,
    1 => l10n.dsInputTomorrow,
    _ => _dayFormat(context).format(dueAt.toLocal()),
  };
}

/// Picks a due day from a chip, with the choices of `TTDateField`. Null when
/// dismissed; `day` is null for "No date".
Future<({DateTime? day})?> showDuePicker(
  BuildContext context, {
  required DateTime? value,
  required DateTime now,
}) async {
  final l10n = context.l10n;
  DateTime dayOf(DateTime date, [int offset = 0]) =>
      DateTime(date.year, date.month, date.day + offset);
  final today = dayOf(now);
  final current = value == null ? null : dayOf(value.toLocal());

  final picked = await showTTPicker<({DateTime? day, bool other})>(
    context: context,
    title: l10n.tfmDueLabel,
    builder: (context, title) {
      TTOptionRow quick(String label, int days) {
        final day = dayOf(today, days);
        return TTOptionRow(
          label: label,
          trailingText: _dayFormat(context).format(day),
          selected: day == current,
          onTap: () => Navigator.pop(context, (day: day, other: false)),
        );
      }

      final rows = [
        quick(l10n.dsInputToday, 0),
        quick(l10n.dsInputTomorrow, 1),
        quick(l10n.dsInputNextWeek, 7),
        TTOptionRow(
          label: l10n.dsInputNoDate,
          selected: current == null,
          onTap: () => Navigator.pop(context, (day: null, other: false)),
        ),
        TTOptionRow(
          label: l10n.dsInputPickDate,
          leading: Icon(
            AppIcons.calendar,
            size: AppIconSizes.md,
            color: context.colors.textPrimary,
          ),
          onTap: () => Navigator.pop(context, (day: null, other: true)),
        ),
      ];
      return TTPickerBody(
        title: title,
        itemCount: rows.length,
        itemBuilder: (_, index) => rows[index],
      );
    },
  );
  if (picked == null) return null;
  if (!picked.other) return (day: picked.day);
  if (!context.mounted) return null;

  final day = await showDatePicker(
    context: context,
    initialDate: current == null || current.isBefore(today) ? today : current,
    firstDate: today,
    lastDate: DateTime(2100, 12, 31),
    currentDate: today,
  );
  return day == null ? null : (day: dayOf(day));
}
