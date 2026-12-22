import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// The direction [text] is written in: that of its first letter. Null when it
/// has none, as a number.
TextDirection? writtenDirection(String text) => Bidi.startsWithRtl(text)
    ? TextDirection.rtl
    : Bidi.startsWithLtr(text)
    ? TextDirection.ltr
    : null;
