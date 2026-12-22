import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// The page before the task is there: title, state, chain, facts, text.
class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    Widget line(double factor, TextStyle style) => FractionallySizedBox(
      widthFactor: factor,
      child: DefaultTextStyle(style: style, child: const TTSkeleton.line()),
    );
    return TTSkeletonGroup(
      child: SingleChildScrollView(
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        child: TTPage(
          reading: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.x2),
              line(0.9, type.title),
              line(0.5, type.title),
              const SizedBox(height: AppSpace.x3),
              line(0.6, type.label),
              const SizedBox(height: AppSpace.x8),
              Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    const Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TTSkeleton.circle(size: AppIconSizes.md),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.x2),
              line(0.8, type.body),
              const SizedBox(height: AppSpace.x8),
              for (final factor in const [0.6, 0.7, 0.45, 0.5])
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: context.colors.line)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.x3),
                    child: line(factor, type.body),
                  ),
                ),
              const SizedBox(height: AppSpace.x6),
              for (final factor in const [1.0, 0.95, 0.4])
                line(factor, type.body),
            ],
          ),
        ),
      ),
    );
  }
}
