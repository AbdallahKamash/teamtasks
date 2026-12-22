import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// What a tab counts: a number, or with [TTTabCount.atLeast] the part of it
/// that is known so far, shown as "20+".
@immutable
class TTTabCount {
  const TTTabCount(this.value) : isExact = true;
  const TTTabCount.atLeast(this.value) : isExact = false;

  final int value;
  final bool isExact;

  @override
  bool operator ==(Object other) =>
      other is TTTabCount && other.value == value && other.isExact == isExact;

  @override
  int get hashCode => Object.hash(value, isExact);

  @override
  String toString() => isExact ? '$value' : '$value+';
}

/// Text tabs on a hairline. The selected one is underlined in ink. The row
/// scrolls when the labels do not fit.
class TTTabs extends StatefulWidget {
  const TTTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
    this.counts,
    this.margin,
  }) : assert(counts == null || counts.length == labels.length);

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  /// One entry per label; null shows no count.
  final List<TTTabCount?>? counts;

  /// Start and end padding of the row; the page margin when null.
  final double? margin;

  @override
  State<TTTabs> createState() => _TTTabsState();
}

class _TTTabsState extends State<TTTabs> {
  late List<GlobalKey> _keys = _newKeys();

  List<GlobalKey> _newKeys() =>
      List.generate(widget.labels.length, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _revealSelected(animate: false);
  }

  @override
  void didUpdateWidget(TTTabs old) {
    super.didUpdateWidget(old);
    if (old.labels.length != widget.labels.length) _keys = _newKeys();
    if (old.index != widget.index) _revealSelected();
  }

  void _revealSelected({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.index >= _keys.length) return;
      final tab = _keys[widget.index].currentContext;
      if (tab == null) return;
      // Only this row: Scrollable.ensureVisible would also move the page.
      final render = tab.findRenderObject();
      final position = Scrollable.maybeOf(tab)?.position;
      if (render == null || position == null) return;
      unawaited(
        position.ensureVisible(
          render,
          alignment: 0.5,
          duration: animate && !AppMotion.reduced(context)
              ? AppMotion.base
              : Duration.zero,
          curve: AppMotion.standard,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final margin = widget.margin ?? AppBreakpoints.margin(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.line)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            primary: false,
            // Each tab is padded, so its touch feedback surrounds the label;
            // the row gives that padding back to keep the label on the margin.
            padding: EdgeInsets.symmetric(
              horizontal: (margin - _Tab.padding).clamp(0, double.infinity),
            ),
            child: Semantics(
              role: SemanticsRole.tabBar,
              container: true,
              explicitChildNodes: true,
              child: Row(
                children: [
                  for (final (i, label) in widget.labels.indexed)
                    _Tab(
                      key: _keys[i],
                      label: label,
                      count: widget.counts?[i],
                      selected: i == widget.index,
                      onTap: () => widget.onChanged(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  static const double padding = AppSpace.x3;
  static const double _minTarget = 48;
  static const double _underline = 2;

  final String label;
  final TTTabCount? count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;

    return Semantics(
      role: SemanticsRole.tab,
      container: true,
      selected: selected,
      child: TTTappable(
        onTap: onTap,
        haptic: !selected,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: _minTarget,
            minHeight: _minTarget,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: padding),
              child: AnimatedContainer(
                duration: AppMotion.resolve(context, AppMotion.fast),
                constraints: const BoxConstraints(minHeight: _minTarget),
                padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: _underline,
                      color: selected
                          ? colors.textPrimary
                          : colors.textPrimary.withValues(alpha: 0),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [
                        // Holds the width of the heavier selected label, so
                        // selecting a tab does not move its neighbours.
                        ExcludeSemantics(
                          child: Visibility.maintain(
                            visible: false,
                            child: RichText(
                              text: TextSpan(
                                text: label,
                                style: type.bodyStrong,
                              ),
                              textScaler: MediaQuery.textScalerOf(context),
                            ),
                          ),
                        ),
                        Text(
                          label,
                          style: selected
                              ? type.bodyStrong
                              : type.body.copyWith(color: colors.textSecondary),
                        ),
                      ],
                    ),
                    if (count case final count?) ...[
                      const SizedBox(width: AppSpace.x2),
                      Text(
                        '$count',
                        // Right-to-left text would move the plus before the
                        // number.
                        textDirection: TextDirection.ltr,
                        semanticsLabel: count.isExact
                            ? null
                            : context.l10n.polDCountAtLeast(count.value),
                        style: type.caption.tabular,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
