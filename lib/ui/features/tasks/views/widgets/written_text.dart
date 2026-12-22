import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';

/// The direction [text] is written in: that of its first letter. Null when it
/// has none, as a number.
TextDirection? writtenDirection(String text) => Bidi.startsWithRtl(text)
    ? TextDirection.rtl
    : Bidi.startsWithLtr(text)
    ? TextDirection.ltr
    : null;

/// Text somebody typed, in the direction of its own script: a question mark or
/// an ellipsis goes where the sentence ends. It still starts at the start edge
/// of the page.
class WrittenText extends StatelessWidget {
  const WrittenText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    textDirection: writtenDirection(text),
    textAlign: switch (Directionality.of(context)) {
      TextDirection.ltr => TextAlign.left,
      TextDirection.rtl => TextAlign.right,
    },
  );
}
