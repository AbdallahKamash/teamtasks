import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';

/// Offers [roles] (id to name) for [personName] with [currentRoleId] marked,
/// and returns the chosen id. Null when it was dismissed.
Future<String?> showRolePicker(
  BuildContext context, {
  required String personName,
  required Map<String, String> roles,
  required String? currentRoleId,
}) {
  final entries = roles.entries.toList();
  final heading = context.l10n.pplRoleFor(isolate(personName));
  return showTTPicker<String>(
    context: context,
    title: heading,
    builder: (context, _) => TTPickerBody(
      title: heading,
      itemCount: entries.length,
      itemBuilder: (context, index) => TTOptionRow(
        label: entries[index].value,
        selected: entries[index].key == currentRoleId,
        onTap: () => Navigator.pop(context, entries[index].key),
      ),
    ),
  );
}
