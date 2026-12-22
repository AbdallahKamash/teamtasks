import 'package:material_ui/material_ui.dart';

/// Corner radii.
abstract final class AppShape {
  static const double control = 6;
  static const double container = 10;

  /// The top of sheets, and dialogs.
  static const double sheet = 16;

  /// Avatars, counters and the switch only.
  static const double pill = 999;

  static const BorderRadius controlRadius = BorderRadius.all(
    Radius.circular(control),
  );
  static const BorderRadius containerRadius = BorderRadius.all(
    Radius.circular(container),
  );
  static const BorderRadius sheetRadius = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius dialogRadius = BorderRadius.all(
    Radius.circular(sheet),
  );
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}
