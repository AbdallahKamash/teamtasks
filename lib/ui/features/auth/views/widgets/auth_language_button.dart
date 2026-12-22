import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

/// Switches between the two languages at once. It is named after the other
/// one, in that language, for someone who cannot read this one.
class AuthLanguageButton extends ConsumerWidget {
  const AuthLanguageButton({super.key});

  static const _size = TTButtonSize.sm;

  /// The blank space beside the label.
  static double get inset => _size.horizontalPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final toEnglish = Localizations.localeOf(context).languageCode == 'ar';
    final name = toEnglish ? l10n.languageEnglish : l10n.languageArabic;
    return TTButton(
      label: name,
      semanticLabel: l10n.onbSwitchLanguage(name),
      variant: TTButtonVariant.ghost,
      size: _size,
      onPressed: () => unawaited(
        ref
            .read(appLocaleModeProvider.notifier)
            .setLocaleMode(
              toEnglish
                  ? AppLocalePreference.english
                  : AppLocalePreference.arabic,
            ),
      ),
    );
  }
}
