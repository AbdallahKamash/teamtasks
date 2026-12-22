import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_progress.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_text.dart';

/// A change to the checklist. Applied to whatever the list is at that moment,
/// possibly twice, so it must not matter whether it has been applied already.
typedef _Edit = List<ChecklistItem> Function(List<ChecklistItem> items);

enum _ItemAction { edit, moveUp, moveDown, delete }

/// The steps of the task, as a sliver. Ticks and edits show at once and are
/// taken back when they cannot be saved.
///
/// The list is stored as one value, so an edit is kept as an operation and
/// applied to the newest list; otherwise it would undo what a teammate did
/// meanwhile.
class DetailChecklist extends ConsumerStatefulWidget {
  const DetailChecklist({
    super.key,
    required this.task,
    required this.canEdit,
    required this.busy,
  });

  final TaskModel task;
  final bool canEdit;
  final bool busy;

  @override
  ConsumerState<DetailChecklist> createState() => _DetailChecklistState();
}

class _DetailChecklistState extends ConsumerState<DetailChecklist> {
  static final _random = Random();

  /// Edits on their way, oldest first.
  final _edits = <_Edit>[];
  Future<void>? _lastSave;

  /// Ticks the user set that the live task may not show yet.
  final _ticks = <String, bool>{};
  final _ticking = <String>{};

  final _add = TextEditingController();
  final _addFocus = FocusNode();
  final _rename = TextEditingController();
  final _renameFocus = FocusNode();
  String? _renamingId;
  bool _renameEmpty = false;

  @override
  void initState() {
    super.initState();
    _add.addListener(_rebuild);
    _rename.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(DetailChecklist old) {
    super.didUpdateWidget(old);
    if (old.task.checklist != widget.task.checklist) {
      _ticks.removeWhere((id, _) => !_ticking.contains(id));
    }
  }

  @override
  void dispose() {
    _add.dispose();
    _addFocus.dispose();
    _rename.dispose();
    _renameFocus.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  List<ChecklistItem> get _items {
    var items = widget.task.checklist;
    for (final edit in _edits) {
      items = edit(items);
    }
    return [
      for (final item in items)
        item.copyWith(done: _ticks[item.id] ?? item.done),
    ];
  }

  TaskDetailViewModel get _actions =>
      ref.read(taskDetailViewModelProvider(widget.task.id).notifier);

  // ----------------------------------------------------------------- saving

  /// Ticks run one at a time per item, and only the last wish counts.
  Future<void> _toggle(String id, bool done) async {
    setState(() => _ticks[id] = done);
    if (!_ticking.add(id)) return;
    try {
      while (mounted) {
        final wanted = _ticks[id];
        if (wanted == null) break;
        final saved = await _actions.toggleChecklistItem(
          widget.task,
          id,
          wanted,
        );
        if (!mounted) return;
        if (!saved) {
          setState(() => _ticks.remove(id));
          break;
        }
        if (_ticks[id] == wanted) break;
      }
    } finally {
      _ticking.remove(id);
    }
  }

  /// Shows [edit] at once and saves it after the ones before it. Returns
  /// whether it was saved.
  Future<bool> _save(_Edit edit) async {
    final l10n = context.l10n;
    setState(() => _edits.add(edit));
    final previous = _lastSave;
    final finished = Completer<void>();
    _lastSave = finished.future;
    try {
      if (previous != null) await previous;
      if (!mounted) return false;
      // This one and any before it that the live task does not show yet.
      final count = _edits.indexOf(edit) + 1;
      var items = widget.task.checklist;
      for (final edit in _edits.take(count)) {
        items = edit(items);
      }
      items = [
        for (final item in items)
          item.copyWith(done: _ticks[item.id] ?? item.done),
      ];
      return await _actions.setChecklist(widget.task, items);
    } on InvalidChecklistException catch (e) {
      if (mounted) TTSnackbar.error(context, _problem(l10n, e.problem));
      return false;
    } finally {
      finished.complete();
      if (identical(_lastSave, finished.future)) _lastSave = null;
      if (mounted) setState(() => _edits.remove(edit));
    }
  }

  static String _problem(AppLocalizations l10n, ChecklistProblem problem) =>
      switch (problem) {
        ChecklistProblem.tooManyItems => l10n.tdtStepsFull(
          ChecklistItem.maxItems,
        ),
        ChecklistProblem.emptyTitle => l10n.tdtStepEmpty,
        ChecklistProblem.titleTooLong => l10n.tdtStepTooLong(
          1,
          ChecklistItem.maxTitleLength,
        ),
        ChecklistProblem.duplicateId => l10n.taskUpdateErrorToast,
      };

  /// Measured as it is stored: trimmed, in UTF-16 units.
  static String? _tooLong(AppLocalizations l10n, String text) {
    final over = text.trim().length - ChecklistItem.maxTitleLength;
    return over <= 0
        ? null
        : l10n.tdtStepTooLong(over, ChecklistItem.maxTitleLength);
  }

  // ---------------------------------------------------------------- editing

  Future<void> _addItem() async {
    final title = _add.text.trim();
    if (title.isEmpty || _tooLong(context.l10n, title) != null) return;
    if (_items.length >= ChecklistItem.maxItems) return;
    final item = ChecklistItem(id: _newId(), title: title);
    _add.clear();
    final saved = await _save(
      (items) => items.any((i) => i.id == item.id) ? items : [...items, item],
    );
    // Nothing typed is lost, unless the next step is being typed already.
    if (!saved && mounted && _add.text.isEmpty) _add.text = title;
  }

  String _newId() {
    String part() => _random.nextInt(1 << 32).toRadixString(36);
    return 'c${part()}${part()}';
  }

  void _startRename(ChecklistItem item) {
    setState(() {
      _renamingId = item.id;
      _renameEmpty = false;
    });
    _rename.text = item.title;
    _renameFocus.requestFocus();
  }

  Future<void> _saveRename() async {
    final id = _renamingId;
    if (id == null) return;
    final title = _rename.text.trim();
    if (title.isEmpty) {
      setState(() => _renameEmpty = true);
      return;
    }
    if (_tooLong(context.l10n, title) != null) return;
    final before = _items.where((item) => item.id == id).firstOrNull;
    setState(() => _renamingId = null);
    if (before == null || before.title == title) return;
    final saved = await _save(
      (items) => [
        for (final item in items)
          item.id == id ? item.copyWith(title: title) : item,
      ],
    );
    if (!saved && mounted && _renamingId == null) {
      _startRename(before);
      _rename.text = title;
    }
  }

  void _delete(String id) => unawaited(
    _save(
      (items) => [
        for (final item in items)
          if (item.id != id) item,
      ],
    ),
  );

  void _move(String id, int to) => unawaited(
    _save((items) {
      final item = items.where((item) => item.id == id).firstOrNull;
      if (item == null) return items;
      final rest = [
        for (final item in items)
          if (item.id != id) item,
      ];
      return rest..insert(to.clamp(0, rest.length), item);
    }),
  );

  void _onAction(_ItemAction action, ChecklistItem item) {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index < 0) return;
    switch (action) {
      case _ItemAction.edit:
        _startRename(item);
      case _ItemAction.moveUp:
        _move(item.id, index - 1);
      case _ItemAction.moveDown:
        _move(item.id, index + 1);
      case _ItemAction.delete:
        _delete(item.id);
    }
  }

  // ----------------------------------------------------------------- layout

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items.isEmpty && !widget.canEdit) return const SliverToBoxAdapter();
    final canEdit = widget.canEdit;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: TTPage(reading: true, child: _header(items))),
        SliverReorderableList(
          itemCount: items.length,
          onReorderItem: (from, to) => _move(items[from].id, to),
          proxyDecorator: (child, _, _) =>
              Material(color: context.colors.surfaceSunken, child: child),
          itemBuilder: (context, index) => TTPage(
            key: ValueKey(items[index].id),
            reading: true,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: context.colors.line)),
              ),
              child: items[index].id == _renamingId && canEdit
                  ? _renameRow()
                  : _row(items, index),
            ),
          ),
        ),
        if (canEdit)
          SliverToBoxAdapter(
            child: TTPage(
              reading: true,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpace.x3),
                child: _addRow(items.length),
              ),
            ),
          ),
      ],
    );
  }

  Widget _header(List<ChecklistItem> items) {
    final l10n = context.l10n;
    final done = items.where((item) => item.done).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TTSectionHeader(
          title: l10n.tdtChecklist,
          margin: 0,
          action: items.isEmpty
              ? null
              : Text(
                  l10n.tdtChecklistCount(done, items.length),
                  style: context.type.label.tabular,
                ),
        ),
        if (items.isNotEmpty)
          TTProgress.bar(
            value: done / items.length,
            semanticLabel: l10n.tdtChecklist,
          ),
      ],
    );
  }

  Widget _row(List<ChecklistItem> items, int index) {
    final l10n = context.l10n;
    final item = items[index];
    final canEdit = widget.canEdit;
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 15;
    return Row(
      children: [
        Expanded(
          child: TTCheckbox(
            value: item.done,
            label: item.title,
            onChanged: canEdit && !widget.busy
                ? (done) => unawaited(_toggle(item.id, done))
                : null,
          ),
        ),
        if (canEdit) ...[
          TTMenuButton<_ItemAction>(
            label: l10n.tdtStepOptions(isolated(item.title)),
            onSelected: (action) => _onAction(action, item),
            items: [
              TTMenuItem(
                value: _ItemAction.edit,
                label: l10n.tdtEditStep,
                icon: AppIcons.edit,
              ),
              if (index > 0)
                TTMenuItem(value: _ItemAction.moveUp, label: l10n.tdtMoveUp),
              if (index < items.length - 1)
                TTMenuItem(
                  value: _ItemAction.moveDown,
                  label: l10n.tdtMoveDown,
                ),
              TTMenuItem(
                value: _ItemAction.delete,
                label: l10n.deleteLabel,
                icon: AppIcons.delete,
                destructive: true,
              ),
            ],
          ),
          // The menu offers the same moves to everyone who cannot drag. Large
          // text needs the room more.
          if (items.length > 1 && !largeText)
            ExcludeSemantics(
              child: ReorderableDragStartListener(
                index: index,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: SizedBox.square(
                    dimension: 48,
                    child: Icon(
                      AppIcons.sort,
                      size: AppIconSizes.md,
                      color: context.colors.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _renameRow() {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TTTextField(
              label: l10n.tdtStepLabel,
              showLabel: false,
              controller: _rename,
              focusNode: _renameFocus,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              errorText:
                  _tooLong(l10n, _rename.text) ??
                  (_renameEmpty && _rename.text.trim().isEmpty
                      ? l10n.tdtStepEmpty
                      : null),
              onSubmitted: (_) => unawaited(_saveRename()),
            ),
          ),
          TTIconButton(
            icon: AppIcons.check,
            label: l10n.tdtSaveStep,
            onPressed: () => unawaited(_saveRename()),
          ),
          TTIconButton(
            icon: AppIcons.close,
            label: l10n.cancelLabel,
            onPressed: () => setState(() => _renamingId = null),
          ),
        ],
      ),
    );
  }

  Widget _addRow(int count) {
    final l10n = context.l10n;
    if (count >= ChecklistItem.maxItems && _add.text.isEmpty) {
      return Text(
        l10n.tdtStepsFull(ChecklistItem.maxItems),
        style: context.type.label,
      );
    }
    return TTTextField(
      label: l10n.tdtAddStep,
      showLabel: false,
      hint: l10n.tdtAddStep,
      controller: _add,
      focusNode: _addFocus,
      prefix: const Icon(AppIcons.add),
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      errorText: count >= ChecklistItem.maxItems
          ? l10n.tdtStepsFull(ChecklistItem.maxItems)
          : _tooLong(l10n, _add.text),
      suffix: _add.text.trim().isEmpty
          ? null
          : TTIconButton(
              icon: AppIcons.check,
              label: l10n.tdtAddStep,
              onPressed: () => unawaited(_addItem()),
            ),
      onSubmitted: (_) {
        // Submitting gives up the focus; the next step needs it. Enter in an
        // empty field ends the list.
        if (_add.text.trim().isNotEmpty) _addFocus.requestFocus();
        unawaited(_addItem());
      },
    );
  }
}
