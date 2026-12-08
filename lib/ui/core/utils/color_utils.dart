import 'package:material_ui/material_ui.dart';

/// Shared hex <-> [Color] conversion utilities.
abstract final class ColorUtils {
  /// Parses `#RRGGBB`, `RRGGBB`, `#AARRGGBB`, or `AARRGGBB`.
  /// Returns [fallback] on `null` or malformed input instead of throwing.
  static Color parseHexColor(String? hex, {Color fallback = Colors.purple}) {
    if (hex == null) return fallback;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.isEmpty) return fallback;

    final normalized = cleaned.length == 6 ? 'ff$cleaned' : cleaned;
    if (normalized.length != 8) return fallback;

    final value = int.tryParse(normalized, radix: 16);
    if (value == null) return fallback;
    return Color(value);
  }

  /// Formats [color] as `#rrggbb`.
  static String colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
  }
}
