import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/written_direction.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/checklist_step.dart';

/// From this many steps on, the editor says how many there are.
const int _countFrom = ChecklistItem.maxItems - 10;

/// The steps of a task, edited in place on ruled lines.
class ChecklistEditor extends StatefulWidget {
  const ChecklistEditor({
    super.key,
    required this.items,
    required this.onChanged,
    required this.newStep,
    this.showErrors = false,
    this.enabled = true,
  });

  final List<ChecklistItem> items;
  final ValueChanged<List<ChecklistItem>> onChanged;

  /// The text of the step being added. Owned by the form, which must not lose
  /// it when the user saves without pressing Enter.
  final TextEditingController newStep;

  /// Whether to point out invalid steps the user has not been in yet.
  final bool showErrors;
  final bool enabled;

  @override
  State<ChecklistEditor> createState() => ChecklistEditorState();
}

enum _StepAction { up, down, delete }

class ChecklistEditorState extends State<ChecklistEditor> {
  final _nodes = <String, FocusNode>{};
  final _newNode = FocusNode();
  final _newKey = GlobalKey();

  bool get _isFull => widget.items.length >= ChecklistItem.maxItems;

  FocusNode _nodeOf(String id) => _nodes.putIfAbsent(id, FocusNode.new);

  @override
  void didUpdateWidget(ChecklistEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = {for (final item in widget.items) item.id};
    _nodes.removeWhere((id, node) {
      if (ids.contains(id)) return false;
      // Its field is still in the tree until this frame is built.
      WidgetsBinding.instance.addPostFrameCallback((_) => node.dispose());
      return true;
    });
  }

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    _newNode.dispose();
    super.dispose();
  }

  /// Turns what is typed in the add field into a step. Does nothing when it is
  /// blank or the list is full.
  void commitNewStep() {
    final title = widget.newStep.text.trim();
    if (title.isEmpty || _isFull) return;
    widget.newStep.clear();
    widget.onChanged([
      ...widget.items,
      ChecklistItem(id: newStepId(), title: title),
    ]);
  }

  void _add() {
    if (widget.newStep.text.trim().isEmpty) {
      _newNode.unfocus();
      return;
    }
    commitNewStep();
    // Ready for the next one.
    _newNode.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = _newKey.currentContext;
      if (field == null || !field.mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          field,
          duration: AppMotion.resolve(field, AppMotion.base),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
  }

  /// Moves the focus to the first step that cannot be saved.
  void focusFirstInvalid() {
    for (final item in widget.items) {
      if (validateChecklist([item]) == null) continue;
      _nodeOf(item.id).requestFocus();
      return;
    }
  }

  void _focusAfter(int index) => index + 1 < widget.items.length
      ? _nodeOf(widget.items[index + 1].id).requestFocus()
      : (_isFull ? FocusScope.of(context).unfocus() : _newNode.requestFocus());

  void _rename(int index, String title) => widget.onChanged([
    for (final (i, item) in widget.items.indexed)
      i == index ? item.copyWith(title: title) : item,
  ]);

  void _move(int from, int to) {
    final items = [...widget.items];
    items.insert(to, items.removeAt(from));
    widget.onChanged(items);
  }

  Future<void> _openMenu(BuildContext context, String id, int index) async {
    final l10n = context.l10n;
    final action = await showTTMenu<_StepAction>(
      context,
      title: l10n.tfmStepLabel(index + 1),
      items: [
        TTMenuItem(
          value: _StepAction.up,
          label: l10n.tfmStepMoveUp,
          enabled: index > 0,
        ),
        TTMenuItem(
          value: _StepAction.down,
          label: l10n.tfmStepMoveDown,
          enabled: index < widget.items.length - 1,
        ),
        TTMenuItem(
          value: _StepAction.delete,
          label: l10n.tfmStepDelete,
          icon: AppIcons.delete,
          destructive: true,
        ),
      ],
    );
    if (action == null || !mounted) return;
    final now = widget.items.indexWhere((item) => item.id == id);
    if (now < 0) return;
    switch (action) {
      case _StepAction.up when now > 0:
        _move(now, now - 1);
      case _StepAction.down when now < widget.items.length - 1:
        _move(now, now + 1);
      case _StepAction.delete:
        widget.onChanged([...widget.items]..removeAt(now));
      case _:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final items = widget.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.tfmChecklistLabel, style: type.heading),
        ),
        if (items.isNotEmpty) ...[
          const SizedBox(height: AppSpace.x2),
          ReorderableListView.builder(
            shrinkWrap: true,
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderItem: _move,
            proxyDecorator: (child, _, _) =>
                Material(color: context.colors.surfaceSunken, child: child),
            itemBuilder: (context, index) => _StepRow(
              key: ValueKey(items[index].id),
              item: items[index],
              index: index,
              focusNode: _nodeOf(items[index].id),
              showError: widget.showErrors,
              enabled: widget.enabled,
              onChanged: (title) => _rename(index, title),
              onNext: () => _focusAfter(index),
              onMenu: (context) => _openMenu(context, items[index].id, index),
            ),
          ),
        ],
        const SizedBox(height: AppSpace.x4),
        if (_isFull)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.tfmStepLimit(ChecklistItem.maxItems),
              style: type.label,
            ),
          )
        else
          TTTextField(
            key: _newKey,
            label: l10n.tfmStepAdd,
            controller: widget.newStep,
            focusNode: _newNode,
            enabled: widget.enabled,
            maxLength: ChecklistItem.maxTitleLength,
            showCounter: false,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _add(),
            helper: items.length >= _countFrom
                ? l10n.tfmStepCount(items.length, ChecklistItem.maxItems)
                : null,
            suffix: TTIconButton(
              icon: AppIcons.add,
              label: l10n.tfmStepAddAction,
              onPressed: widget.enabled ? _add : null,
            ),
          ),
      ],
    );
  }
}

class _StepRow extends StatefulWidget {
  const _StepRow({
    super.key,
    required this.item,
    required this.index,
    required this.focusNode,
    required this.showError,
    required this.enabled,
    required this.onChanged,
    required this.onNext,
    required this.onMenu,
  });

  final ChecklistItem item;
  final int index;
  final FocusNode focusNode;
  final bool showError;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback onNext;
  final ValueChanged<BuildContext> onMenu;

  @override
  State<_StepRow> createState() => _StepRowState();
}

class _StepRowState extends State<_StepRow> {
  static const double _target = 48;

  late final _controller = TextEditingController(text: widget.item.title);
  bool _wasFocused = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(_StepRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.title != _controller.text) {
      _controller.text = widget.item.title;
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    _controller.dispose();
    super.dispose();
  }

  void _onFocus() {
    final focused = widget.focusNode.hasFocus;
    setState(() {
      if (_wasFocused && !focused) _left = true;
      _wasFocused = focused;
    });
  }

  String? _error(BuildContext context) {
    if (!widget.showError && !_left) return null;
    return switch (validateChecklist([widget.item])) {
      ChecklistProblem.emptyTitle => context.l10n.tfmStepEmpty,
      ChecklistProblem.titleTooLong => context.l10n.tfmStepTooLong(
        ChecklistItem.maxTitleLength,
      ),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final number = widget.index + 1;
    final focused = widget.focusNode.hasFocus;
    final error = _error(context);
    // One line of text fills the height of the buttons beside it.
    final line = MediaQuery.textScalerOf(
      context,
    ).scale(type.body.fontSize! * type.body.height!);
    final vertical = math.max(AppSpace.x2, (_target - line) / 2);
    final firstRow = line + 2 * vertical;

    return DecoratedBox(
      // Over the content, so the rule can thicken without moving anything.
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: error != null
                ? colors.signal
                : (focused ? colors.focus : colors.line),
            width: focused ? 2 : 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: l10n.tfmStepReorder(number),
            child: ReorderableDragStartListener(
              index: widget.index,
              enabled: widget.enabled,
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: Container(
                  width: _target,
                  height: firstRow,
                  // The glyph sits on the margin; its target does not.
                  alignment: AlignmentDirectional.centerStart,
                  child: Icon(
                    AppIcons.dragHandle,
                    size: AppIconSizes.md,
                    color: colors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
          if (widget.item.done)
            SizedBox(
              height: firstRow,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpace.x2),
                child: Semantics(
                  label: l10n.tfmStepDone,
                  child: const Center(child: ChecklistBox(done: true)),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  label: l10n.tfmStepLabel(number),
                  child: TextField(
                    controller: _controller,
                    focusNode: widget.focusNode,
                    enabled: widget.enabled,
                    minLines: 1,
                    maxLines: null,
                    maxLength: ChecklistItem.maxTitleLength,
                    buildCounter:
                        (
                          _, {
                          required currentLength,
                          required isFocused,
                          required maxLength,
                        }) => null,
                    // Wraps, but Enter goes on instead of breaking the line.
                    keyboardType: TextInputType.text,
                    inputFormatters: [
                      FilteringTextInputFormatter.singleLineFormatter,
                    ],
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    // As in a TTTextField: the step runs in the direction of
                    // its own script, so its question mark ends the sentence.
                    textDirection: writtenDirection(_controller.text),
                    textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
                    style: widget.item.done && !focused
                        ? checklistStepStyle(context, done: true)
                        : type.body,
                    decoration: InputDecoration(
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: vertical),
                    ),
                    onChanged: widget.onChanged,
                    onEditingComplete: widget.onNext,
                  ),
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.x2),
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      child: Text(
                        error,
                        style: type.caption.copyWith(color: colors.signalText),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: firstRow,
            child: Center(
              child: Builder(
                builder: (context) => TTIconButton(
                  icon: AppIcons.more,
                  label: l10n.tfmStepOptions(number),
                  onPressed: widget.enabled
                      ? () => widget.onMenu(context)
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
