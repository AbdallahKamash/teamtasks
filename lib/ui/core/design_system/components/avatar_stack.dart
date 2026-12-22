import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Several people in one line: up to [max] overlapping avatars, then a "+N"
/// chip for the rest. Shows nothing for an empty list.
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.people,
    this.max = 4,
    this.size = 28,
  }) : assert(max > 0);

  final List<({String name, String? imageUrl})> people;
  final int max;

  /// Diameter of each avatar.
  final double size;

  /// The paper ring that separates an avatar from the one below it.
  static const double _ring = 2;

  /// Small enough to leave two initials readable.
  static const double _overlap = 0.15;

  @override
  Widget build(BuildContext context) {
    if (people.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final shown = math.min(people.length, max);
    final rest = people.length - shown;
    final step = size * (1 - _overlap);

    return Semantics(
      label: context.l10n.dsDataPeopleCount(people.length),
      image: true,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.x1,
        children: [
          SizedBox(
            width: size + step * (shown - 1),
            height: size,
            child: Stack(
              // The first avatar sits flush; only its ring is outside.
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < shown; i++)
                  PositionedDirectional(
                    start: step * i - _ring,
                    top: -_ring,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.canvas,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(_ring),
                        child: TTAvatar(
                          name: people[i].name,
                          imageUrl: people[i].imageUrl,
                          size: size,
                          initialsWidth: 1 - 2 * (_overlap + _ring / size),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (rest > 0)
            Container(
              constraints: BoxConstraints(minWidth: size, minHeight: size),
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.x1),
              decoration: BoxDecoration(
                color: colors.surfaceSunken,
                borderRadius: AppShape.pillRadius,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  '+$rest',
                  // Right-to-left text would move the plus after the number.
                  textDirection: TextDirection.ltr,
                  style: context.type.caption.tabular.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
