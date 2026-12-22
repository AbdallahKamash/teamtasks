import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/color_picker/workspace_palette.dart';

double _contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
  return la > lb ? la / lb : lb / la;
}

void main() {
  for (final entry in WorkspaceColor.values) {
    test('${entry.name} works as a plate in both themes', () {
      final color = entry.color;
      expect(
        _contrast(WorkspacePlate.foregroundFor(color), color),
        greaterThanOrEqualTo(4.5),
      );
      for (final theme in [AppColors.light, AppColors.dark]) {
        for (final page in [theme.canvas, theme.surface]) {
          expect(_contrast(color, page), greaterThanOrEqualTo(3));
        }
      }
    });
  }

  test('every colour has a name of its own in both languages', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final names = {for (final c in WorkspaceColor.values) c.label(l10n)};
      expect(names, hasLength(WorkspaceColor.values.length));
    }
  });
}
