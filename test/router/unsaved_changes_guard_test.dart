import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/unsaved_changes_guard.dart';

void main() {
  group('UnsavedChangesGuard', () {
    testWidgets('prompts before discarding when hasUnsavedChanges is true', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: AppTheme.light,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const UnsavedChangesGuard(
                        hasUnsavedChanges: true,
                        child: Scaffold(body: Text('Edit Form')),
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Form'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('تجاهل التغييرات؟'), findsOneWidget);

      await tester.tap(find.text('البقاء'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Form'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('مغادرة'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Form'), findsNothing);
    });
  });
}
