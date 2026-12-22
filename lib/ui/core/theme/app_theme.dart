import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart' as ds;
import 'package:teamtasks/ui/core/design_system/tokens/app_type.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

/// Legacy entry point: the Mistara theme plus [AppSemanticColors], for screens
/// not yet rewritten. New code uses `design_system/theme/app_theme.dart`.
abstract final class AppTheme {
  static String fontFamilyForLocale(Locale locale) =>
      locale.languageCode == 'ar' ? AppFonts.arabic : AppFonts.latin;

  static ThemeData get light => lightFor(const Locale('ar'));
  static ThemeData get dark => darkFor(const Locale('ar'));

  static ThemeData lightFor(Locale locale) =>
      _withLegacy(ds.AppTheme.light(locale));

  static ThemeData darkFor(Locale locale) =>
      _withLegacy(ds.AppTheme.dark(locale));

  static ThemeData _withLegacy(ThemeData theme) => theme.copyWith(
    extensions: [
      ...theme.extensions.values,
      theme.brightness == Brightness.dark
          ? AppSemanticColors.dark
          : AppSemanticColors.light,
    ],
  );
}
