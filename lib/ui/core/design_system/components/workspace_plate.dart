import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A workspace: a square plate in the colour its admin chose, with its logo or
/// the first letter of its name.
///
/// The square sets it apart from people, who are round. This is the only place
/// the workspace colour appears.
class WorkspacePlate extends StatelessWidget {
  const WorkspacePlate({
    super.key,
    required this.name,
    required this.color,
    this.logoUrl,
    this.size = 32,
  });

  final String name;

  /// Any colour; it is drawn opaque.
  final Color color;

  final String? logoUrl;

  /// Side of the square, 28 to 40 dp.
  final double size;

  static const double _letterScale = 0.5;

  /// The plate keeps its colour in both themes, so its ink and paper are the
  /// light theme's in both.
  static final Color _ink = AppColors.light.textPrimary;
  static final Color _paper = AppColors.light.canvas;

  /// Ink or paper, whichever contrasts more with [plate].
  static Color foregroundFor(Color plate) {
    final background = plate.withValues(alpha: 1);
    return _contrast(_ink, background) >= _contrast(_paper, background)
        ? _ink
        : _paper;
  }

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance() + 0.05;
    final lb = b.computeLuminance() + 0.05;
    return la > lb ? la / lb : lb / la;
  }

  @override
  Widget build(BuildContext context) {
    final letter = Monogram.initials(name, words: 1);
    return Semantics(
      label: name.trim(),
      image: true,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: AppShape.controlRadius,
        child: ColoredBox(
          color: color.withValues(alpha: 1),
          child: Monogram(
            text: letter.isEmpty ? context.l10n.avatarFallbackInitial : letter,
            imageUrl: logoUrl,
            size: size,
            fontSize: size * _letterScale,
            color: foregroundFor(color),
          ),
        ),
      ),
    );
  }
}
