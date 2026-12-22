import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/written_text.dart';

final _random = Random();

/// An id no other step has, on this device or a teammate's.
String newStepId() {
  String part() => _random.nextInt(1 << 32).toRadixString(36);
  return 'c${part()}${part()}';
}

/// How the text of a step looks. A done one is struck through and steps back;
/// the line is always there, so that it can fade in.
TextStyle checklistStepStyle(BuildContext context, {required bool done}) {
  final colors = context.colors;
  return context.type.body.copyWith(
    color: done ? colors.textTertiary : colors.textPrimary,
    decoration: TextDecoration.lineThrough,
    decorationColor: done
        ? colors.textTertiary
        : colors.textPrimary.withValues(alpha: 0),
  );
}

/// The box of a step. Says nothing to screen readers: its row does.
class ChecklistBox extends StatelessWidget {
  const ChecklistBox({super.key, required this.done});

  static const BorderRadius _radius = BorderRadius.all(
    Radius.circular(AppSpace.x1),
  );

  final bool done;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = colors.textPrimary;
    return AnimatedContainer(
      duration: AppMotion.resolve(context, AppMotion.fast),
      width: AppIconSizes.md,
      height: AppIconSizes.md,
      decoration: BoxDecoration(
        color: done ? ink : ink.withValues(alpha: 0),
        borderRadius: _radius,
        border: Border.all(color: done ? ink : colors.lineStrong, width: 2),
      ),
      child: done
          ? Icon(AppIcons.check, size: AppIconSizes.sm, color: colors.canvas)
          : null,
    );
  }
}

/// One step of a checklist. The whole row ticks it; without [onChanged] it is
/// there to be read.
class ChecklistStep extends StatelessWidget {
  const ChecklistStep({
    super.key,
    required this.title,
    required this.done,
    required this.index,
    required this.total,
    required this.onChanged,
  });

  static const double _minHeight = 48;

  final String title;
  final bool done;

  /// The place in the list, from 0.
  final int index;
  final int total;

  /// Gives the haptic itself, or gets the usual one.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onChanged = this.onChanged;
    return Semantics(
      container: true,
      enabled: onChanged != null,
      checked: done,
      label: done
          ? l10n.polBStepDone(title, index + 1, total)
          : l10n.polBStep(title, index + 1, total),
      child: TTTappable(
        onTap: onChanged == null ? null : () => onChanged(!done),
        borderRadius: AppShape.controlRadius,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
              child: Row(
                children: [
                  ChecklistBox(done: done),
                  const SizedBox(width: AppSpace.x3),
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: AppMotion.resolve(context, AppMotion.fast),
                      style: checklistStepStyle(context, done: done),
                      child: WrittenText(title),
                    ),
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
