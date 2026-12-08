import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

/// Delegates compatible with Flutter 3.50's split `material_ui` and
/// `cupertino_ui` packages alongside generated [AppLocalizations.delegate].
const List<LocalizationsDelegate<dynamic>> kAppLocalizationDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

/// Non-nullable, test-safe access to [AppLocalizations] from any [BuildContext].
extension AppLocalizationsContextX on BuildContext {
  AppLocalizations get l10n {
    try {
      return AppLocalizations.of(this);
    } catch (_) {
      final locale = Localizations.maybeLocaleOf(this);
      final code = locale?.languageCode == 'en' ? 'en' : 'ar';
      return lookupAppLocalizations(Locale(code));
    }
  }

  bool get isRtl => Directionality.of(this) == TextDirection.rtl;
}
