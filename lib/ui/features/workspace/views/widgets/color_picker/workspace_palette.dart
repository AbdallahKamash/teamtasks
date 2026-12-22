import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';

/// The colours a workspace plate can have, in the order of the picker.
///
/// Every one keeps its letter at 4.5:1 and stands out from the page at 3:1 in
/// both themes, which a test checks. There is no red: vermilion is the signal.
enum WorkspaceColor {
  blue(Color(0xFF2F6BDB)),
  indigo(Color(0xFF5B5FD6)),
  purple(Color(0xFF8652D1)),
  rose(Color(0xFFB8437A)),
  brown(Color(0xFF96653A)),
  amber(Color(0xFFA68013)),
  olive(Color(0xFF6F7420)),
  green(Color(0xFF2E7F45)),
  teal(Color(0xFF0F7F7A)),
  slate(Color(0xFF647080));

  const WorkspaceColor(this.color);

  final Color color;

  String label(AppLocalizations l10n) => switch (this) {
    blue => l10n.wspColorBlue,
    indigo => l10n.wspColorIndigo,
    purple => l10n.wspColorPurple,
    rose => l10n.wspColorRose,
    brown => l10n.wspColorBrown,
    amber => l10n.wspColorAmber,
    olive => l10n.wspColorOlive,
    green => l10n.wspColorGreen,
    teal => l10n.wspColorTeal,
    slate => l10n.wspColorSlate,
  };

  static bool contains(Color color) =>
      values.any((entry) => isSameColor(entry.color, color));
}

/// Whether [a] and [b] are stored as the same colour.
bool isSameColor(Color a, Color b) =>
    ColorUtils.colorToHex(a) == ColorUtils.colorToHex(b);
