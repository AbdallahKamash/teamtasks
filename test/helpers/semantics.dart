import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a screen reader finds on screen, one line per node in reading order:
///
/// ```text
/// button, selected: "Mine"
/// header: "Today"
/// switch on: "Sound"
/// ```
///
/// Nodes that say and do nothing are left out, unless they are live. Call
/// `tester.ensureSemantics()` before pumping.
List<String> describeSemantics(WidgetTester tester) {
  final lines = <String>[];
  void visit(SemanticsNode node) {
    if (node.isInvisible || node.flagsCollection.isHidden) return;
    final line = _describe(node.getSemanticsData());
    if (line != null) lines.add(line);
    if (node.mergeAllDescendantsIntoThisNode) return;
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(visit);
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return lines;
}

String? _describe(SemanticsData data) {
  final flags = data.flagsCollection;
  final traits = [
    if (flags.isTextField) 'text field',
    if (data.role == SemanticsRole.tab) 'tab',
    if (flags.isButton) 'button',
    if (flags.isHeader) 'header',
    if (flags.isImage) 'image',
    if (flags.isInMutuallyExclusiveGroup) 'one of a group',
    switch (flags.isChecked) {
      CheckedState.isTrue => 'checked',
      CheckedState.isFalse => 'unchecked',
      _ => null,
    },
    switch (flags.isToggled) {
      Tristate.isTrue => 'on',
      Tristate.isFalse => 'off',
      _ => null,
    },
    switch (flags.isExpanded) {
      Tristate.isTrue => 'expanded',
      Tristate.isFalse => 'collapsed',
      _ => null,
    },
    if (flags.isSelected == Tristate.isTrue) 'selected',
    if (flags.isEnabled == Tristate.isFalse) 'disabled',
    if (data.validationResult == SemanticsValidationResult.invalid) 'invalid',
    if (flags.isLiveRegion) 'live',
  ].nonNulls.join(', ');
  String clean(String text) => text.replaceAll('\n', ' | ');
  final says = [
    if (data.label.isNotEmpty) '"${clean(data.label)}"',
    if (data.value.isNotEmpty) '= ${clean(data.value)}',
    if (data.hint.isNotEmpty) '(${clean(data.hint)})',
    if (data.tooltip.isNotEmpty) 'tooltip ${clean(data.tooltip)}',
  ].join(' ');
  if (says.isEmpty && !flags.isLiveRegion && !flags.isButton) return null;
  return [if (traits.isNotEmpty) traits, if (says.isNotEmpty) says].join(': ');
}
