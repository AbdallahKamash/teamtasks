import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A count in a pill. Shows nothing at zero and "99+" above 99; screen readers
/// always hear the real number.
class TTCounter extends StatelessWidget {
  const TTCounter({
    super.key,
    required this.count,
    this.signal = false,
    this.semanticLabel,
  });

  final int count;

  /// Fills the pill with signal. Only for unread items.
  final bool signal;

  /// What is counted, for example "3 comments". Defaults to "3 unread" when
  /// [signal] is set and to the bare number otherwise.
  final String? semanticLabel;

  static const int _cap = 99;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final colors = context.colors;
    // Grows with the text, so a single digit stays in a circle.
    final side = MediaQuery.textScalerOf(context).scale(AppSpace.x5);
    return Semantics(
      label:
          semanticLabel ??
          (signal ? context.l10n.dsDataUnreadCount(count) : '$count'),
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(minWidth: side, minHeight: side),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.x1),
        decoration: BoxDecoration(
          color: signal ? colors.signal : colors.textPrimary,
          borderRadius: AppShape.pillRadius,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            count > _cap ? '$_cap+' : '$count',
            // Right-to-left text would move the plus before the number.
            textDirection: TextDirection.ltr,
            maxLines: 1,
            style: context.type.caption.tabular.copyWith(
              color: signal ? colors.onSignal : colors.canvas,
            ),
          ),
        ),
      ),
    );
  }
}
