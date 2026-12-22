import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A person: their picture, or their initials on a neutral circle.
///
/// The circle is never coloured. The workspace plate is the only other
/// saturated colour allowed on screen.
class TTAvatar extends StatelessWidget {
  const TTAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 32,
    this.initialsWidth = _initialsWidth,
  });

  final String name;

  /// An http(s) address. The initials stay when it is missing, invalid, still
  /// loading or failed.
  final String? imageUrl;

  /// Diameter of the circle.
  final double size;

  /// The part of [size] that the initials stay within. Lower it where
  /// something covers the edge of the circle.
  final double initialsWidth;

  static const double _initialsScale = 0.38;

  /// The most the initials may take of the diameter: at this width the corners
  /// of the line still lie inside the circle. Wider ones are drawn smaller.
  static const double _initialsWidth = 0.66;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final initials = Monogram.initials(name);
    return Semantics(
      label: name.trim().isEmpty
          ? context.l10n.avatarDefaultLabel
          : name.trim(),
      image: true,
      excludeSemantics: true,
      child: ClipOval(
        child: ColoredBox(
          color: colors.surfaceSunken,
          child: Monogram(
            text: initials.isEmpty
                ? context.l10n.avatarFallbackInitial
                : initials,
            imageUrl: imageUrl,
            size: size,
            fontSize: size * _initialsScale,
            lettersWidth: size * initialsWidth,
            color: colors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// The inside of an avatar or a workspace plate: a square picture, with
/// letters in its place until it has loaded and whenever it cannot.
///
/// The letters are part of a fixed-size picture, so they do not follow the
/// system text size; the name itself is in the semantics or written beside it.
class Monogram extends StatelessWidget {
  const Monogram({
    super.key,
    required this.text,
    required this.imageUrl,
    required this.size,
    required this.fontSize,
    required this.color,
    this.lettersWidth,
  });

  final String text;
  final String? imageUrl;
  final double size;
  final double fontSize;
  final Color color;

  /// Wider letters are drawn smaller. Defaults to [size].
  final double? lettersWidth;

  /// Invisible direction marks, which would otherwise count as a letter.
  static final _bidiMarks = RegExp(
    '[\u200E\u200F\u061C\u202A-\u202E\u2066-\u2069]',
  );
  static final _whitespace = RegExp(r'\s+');

  static final _arabic = RegExp(r'\p{Script=Arabic}', unicode: true);

  /// Keeps two initials from joining into what looks like a word.
  static const _nonJoiner = '\u200C';

  /// The first letters of the first [words] words of [name]. One letter for a
  /// name in Arabic: its letters are wide and not made to stand side by side,
  /// so two would have to be too small to read.
  static String initials(String name, {int words = 2}) {
    final letters = name
        .replaceAll(_bidiMarks, '')
        .split(_whitespace)
        .where((word) => word.isNotEmpty)
        .take(words)
        .map((word) => word.characters.first.toUpperCase());
    if (letters.isEmpty) return '';
    if (_arabic.hasMatch(letters.first)) return letters.first;
    return letters.join(_nonJoiner);
  }

  @override
  Widget build(BuildContext context) {
    final letters = Center(
      child: SizedBox(
        width: lettersWidth ?? size,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            textScaler: TextScaler.noScaling,
            style: context.type.bodyStrong.copyWith(
              color: color,
              fontSize: fontSize,
              height: 1,
            ),
          ),
        ),
      ),
    );
    final url = imageUrl?.trim() ?? '';
    return SizedBox.square(
      dimension: size,
      child: ValidationService.isValidHttpUrl(url)
          ? Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .ceil(),
              gaplessPlayback: true,
              frameBuilder: (_, child, frame, _) =>
                  frame == null ? letters : child,
              errorBuilder: (_, _, _) => letters,
            )
          : letters,
    );
  }
}
