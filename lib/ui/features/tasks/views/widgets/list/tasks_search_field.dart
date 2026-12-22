import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// The search row under the tabs. Its button clears the text, or closes the
/// row when there is none.
class TasksSearchField extends StatefulWidget {
  const TasksSearchField({
    super.key,
    required this.text,
    required this.onChanged,
    required this.onClear,
    required this.onClose,
  });

  final String text;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onClose;

  @override
  State<TasksSearchField> createState() => _TasksSearchFieldState();
}

class _TasksSearchFieldState extends State<TasksSearchField> {
  late final _controller = TextEditingController(text: widget.text);
  final _focus = FocusNode();

  @override
  void didUpdateWidget(TasksSearchField old) {
    super.didUpdateWidget(old);
    // Cleared from elsewhere. Anything else the field said itself.
    if (widget.text.isEmpty && old.text.isNotEmpty) _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final blank = widget.text.isEmpty;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppBreakpoints.margin(context),
        vertical: AppSpace.x3,
      ),
      child: TTTextField(
        label: l10n.dsInputSearch,
        showLabel: false,
        hint: l10n.tasksSearchHint,
        controller: _controller,
        focusNode: _focus,
        autofocus: true,
        textInputAction: TextInputAction.search,
        prefix: const Icon(AppIcons.search, size: AppIconSizes.md),
        suffix: TTIconButton(
          icon: AppIcons.close,
          label: blank ? l10n.tslCloseSearch : l10n.searchClearTooltip,
          onPressed: blank
              ? widget.onClose
              : () {
                  widget.onClear();
                  _focus.requestFocus();
                },
        ),
        onChanged: widget.onChanged,
      ),
    );
  }
}
