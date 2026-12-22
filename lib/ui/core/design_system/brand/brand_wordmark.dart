import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/brand/brand_mark.dart';

/// The mark followed by the app's name, aligned to the start edge.
///
/// The mark sits on the start side: left in English, right in Arabic. The
/// caller passes the localized [title].
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({
    required this.title,
    super.key,
    this.markSize = 32,
    this.brightness,
  });

  final String title;

  /// Diameter of the mark. The title is sized from it.
  final double markSize;

  /// Brightness of the background behind the wordmark. Defaults to the
  /// theme's.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final resolved = brightness ?? Theme.of(context).brightness;
    final ink = resolved == Brightness.dark
        ? BrandMarkColors.darkInk
        : BrandMarkColors.ink;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The title already names the app to a screen reader.
        ExcludeSemantics(
          child: BrandMark(size: markSize, brightness: resolved),
        ),
        SizedBox(width: markSize * 0.375),
        Flexible(
          child: Text(
            title,
            textAlign: TextAlign.start,
            style: DefaultTextStyle.of(context).style.copyWith(
              color: ink,
              fontSize: markSize * 0.6875,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
