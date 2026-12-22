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
  });

  final String name;

  /// An http(s) address. The initials stay when it is missing, invalid, still
  /// loading or failed.
  final String? imageUrl;

  /// Diameter of the circle.
  final double size;

  static const double _initialsScale = 0.38;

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
  });

  final String text;
  final String? imageUrl;
  final double size;
  final double fontSize;
  final Color color;

  /// Invisible direction marks, which would otherwise count as a letter.
  static final _bidiMarks = RegExp(
    '[\u200E\u200F\u061C\u202A-\u202E\u2066-\u2069]',
  );
  static final _whitespace = RegExp(r'\s+');

  /// Keeps two Arabic initials from joining into what looks like a word.
  static const _nonJoiner = '\u200C';

  /// The first letters of the first [words] words of [name].
  static String initials(String name, {int words = 2}) => name
      .replaceAll(_bidiMarks, '')
      .split(_whitespace)
      .where((word) => word.isNotEmpty)
      .take(words)
      .map((word) => word.characters.first.toUpperCase())
      .join(_nonJoiner);

  @override
  Widget build(BuildContext context) {
    final letters = Center(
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
