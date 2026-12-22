import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

@immutable
class TTMenuItem<T> {
  const TTMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
    this.enabled = true,
    this.selected = false,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// Drawn in the signal colour. Only for actions that destroy something.
  final bool destructive;
  final bool enabled;

  /// The current choice of a menu that picks one value: a check at the end
  /// edge, so that all labels keep the same start.
  final bool selected;

  Color _color(AppColors colors) {
    if (!enabled) return colors.textTertiary;
    return destructive ? colors.signalText : colors.textPrimary;
  }
}

/// Offers [items] and returns the value of the chosen one, or null.
///
/// A sheet on compact widths. On wider ones a popup under the widget that
/// [context] belongs to, so pass the context of the button that opened it.
Future<T?> showTTMenu<T>(
  BuildContext context, {
  required List<TTMenuItem<T>> items,
  String? title,
  bool useRootNavigator = true,
}) {
  if (context.windowClass == WindowClass.compact) {
    return showTTSheet<T>(
      context,
      title: title,
      padded: false,
      useRootNavigator: useRootNavigator,
      builder: (context) => Column(
        children: [
          for (final (i, item) in items.indexed)
            _SheetItem(item: item, isLast: i == items.length - 1),
        ],
      ),
    );
  }

  final anchor = context.findRenderObject()! as RenderBox;
  final overlay =
      Navigator.of(
            context,
            rootNavigator: useRootNavigator,
          ).overlay!.context.findRenderObject()!
          as RenderBox;
  final below = anchor.localToGlobal(
    Offset(0, anchor.size.height),
    ancestor: overlay,
  );

  return showMenu<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    clipBehavior: Clip.antiAlias,
    popUpAnimationStyle: AppMotion.reduced(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: AppMotion.base,
            reverseDuration: AppMotion.fast,
            curve: AppMotion.enter,
            reverseCurve: AppMotion.exit,
          ),
    position: RelativeRect.fromRect(
      below & Size(anchor.size.width, 0),
      Offset.zero & overlay.size,
    ),
    items: [
      for (final item in items)
        PopupMenuItem<T>(
          value: item.value,
          enabled: item.enabled,
          onTap: () => unawaited(AppHaptics.selection()),
          padding: EdgeInsets.zero,
          child: _PopupRow(item),
        ),
    ],
  );
}

/// Fills its menu item, so that the focus ring surrounds all of it.
class _PopupRow extends StatelessWidget {
  const _PopupRow(this.item);

  final TTMenuItem<Object?> item;

  @override
  Widget build(BuildContext context) {
    final color = item._color(context.colors);
    return TTFocusRing(
      focused: Focus.of(context).hasFocus,
      offset: TTFocusRing.inside,
      child: Container(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.x4,
          vertical: AppSpace.x2,
        ),
        child: Semantics(
          selected: item.selected ? true : null,
          child: Row(
            children: [
              if (item.icon != null) ...[
                Icon(item.icon, size: AppIconSizes.md, color: color),
                const SizedBox(width: AppSpace.x3),
              ],
              Expanded(
                child: Text(
                  item.label,
                  style: context.type.body.copyWith(color: color),
                ),
              ),
              if (item.selected) ...[
                const SizedBox(width: AppSpace.x3),
                _Check(color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetItem<T> extends StatelessWidget {
  const _SheetItem({required this.item, required this.isLast});

  final TTMenuItem<T> item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = item._color(context.colors);
    final row = TTListRow(
      leading: item.icon == null
          ? null
          : Icon(item.icon, size: AppIconSizes.md, color: color),
      title: Text(item.label, style: TextStyle(color: color)),
      trailing: item.selected ? _Check(color) : null,
      selected: item.selected,
      showDivider: !isLast,
      onTap: item.enabled ? () => Navigator.pop(context, item.value) : null,
    );
    if (item.enabled) return row;
    return MergeSemantics(
      child: Semantics(button: true, enabled: false, child: row),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) =>
      Icon(AppIcons.check, size: AppIconSizes.md, color: color);
}

/// A "more" button that opens a [showTTMenu] with [items].
class TTMenuButton<T> extends StatelessWidget {
  const TTMenuButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.icon = AppIcons.more,
    this.label,
    this.title,
    this.useRootNavigator = true,
  });

  final List<TTMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final IconData icon;

  /// The button's name for screen readers; "More" when null.
  final String? label;

  /// Names the sheet on compact widths.
  final String? title;
  final bool useRootNavigator;

  @override
  Widget build(BuildContext context) {
    return TTIconButton(
      icon: icon,
      label: label ?? context.l10n.dsLayoutMore,
      onPressed: items.isEmpty
          ? null
          : () async {
              final value = await showTTMenu<T>(
                context,
                items: items,
                title: title,
                useRootNavigator: useRootNavigator,
              );
              if (value != null && context.mounted) onSelected(value);
            },
    );
  }
}
