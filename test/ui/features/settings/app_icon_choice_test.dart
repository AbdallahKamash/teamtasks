import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/app_icon_service.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_segmented.dart';
import 'package:teamtasks/ui/features/settings/view_models/app_icon_view_model.dart';

import '../../../helpers/pump_app.dart';
import 'settings_harness.dart';

final _choice = find.byType(TTSegmented<AppIconStyle>);

Future<void> _tap(WidgetTester tester, String label) async {
  final segment = find.descendant(of: _choice, matching: find.text(label));
  await tester.ensureVisible(segment);
  await tester.pumpAndSettle();
  await tester.tap(segment);
  await tester.pumpAndSettle();
}

/// Answers the question that choosing another icon asks.
Future<void> _answer(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

AppIconStyle _selected(WidgetTester tester) =>
    tester.widget<TTSegmented<AppIconStyle>>(_choice).selected;

void main() {
  testWidgets('is left out where the icon cannot be chosen', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings);
    expect(_choice, findsNothing);
    expect(find.text(h.l10n.stgAppIcon), findsNothing);
    expect(find.text(h.l10n.stgAppIconNote), findsNothing);
  });

  testWidgets('shows the icon in use and changes it', (tester) async {
    final h = SettingsHarness()..appIcon.style = AppIconStyle.light;
    await h.pump(tester, AppRoutes.settings);
    expect(find.text(h.l10n.stgAppIcon), findsOneWidget);
    expect(find.text(h.l10n.stgAppIconNote), findsOneWidget);
    expect(_selected(tester), AppIconStyle.light);

    await _tap(tester, h.l10n.themeDark);
    // Nothing changes before the person has read that the app will close.
    expect(find.text(h.l10n.stgAppIconConfirmTitle), findsOneWidget);
    expect(find.text(h.l10n.stgAppIconConfirmMessage), findsOneWidget);
    expect(h.appIcon.chosen, isEmpty);

    await _answer(tester, h.l10n.stgAppIconConfirm);
    expect(h.appIcon.chosen, [AppIconStyle.dark]);
    expect(_selected(tester), AppIconStyle.dark);
    expect(find.text(h.l10n.stgAppIconFailed), findsNothing);
  });

  testWidgets('cancelling keeps the icon', (tester) async {
    final h = SettingsHarness()..appIcon.style = AppIconStyle.light;
    await h.pump(tester, AppRoutes.settings);

    await _tap(tester, h.l10n.themeDark);
    await _answer(tester, h.l10n.cancelLabel);
    expect(h.appIcon.chosen, isEmpty);
    expect(_selected(tester), AppIconStyle.light);
    expect(find.text(h.l10n.stgAppIconConfirmTitle), findsNothing);
  });

  testWidgets('choosing the icon in use asks for nothing', (tester) async {
    final h = SettingsHarness()..appIcon.style = AppIconStyle.dark;
    await h.pump(tester, AppRoutes.settings);

    await _tap(tester, h.l10n.themeDark);
    expect(find.text(h.l10n.stgAppIconConfirmTitle), findsNothing);
    expect(h.appIcon.chosen, isEmpty);
    expect(_selected(tester), AppIconStyle.dark);
  });

  testWidgets('a refusal goes back to the old icon and says so', (
    tester,
  ) async {
    final h = SettingsHarness()
      ..appIcon.style = AppIconStyle.light
      ..appIcon.refuses = true;
    await h.pump(tester, AppRoutes.settings);

    await _tap(tester, h.l10n.themeDark);
    await _answer(tester, h.l10n.stgAppIconConfirm);
    expect(_selected(tester), AppIconStyle.light);
    expect(find.text(h.l10n.stgAppIconFailed), findsOneWidget);
    expect(
      h.container.read(appIconViewModelProvider).value,
      AppIconStyle.light,
    );
  });

  testWidgets('reads in Arabic, from the right', (tester) async {
    final h = SettingsHarness()..appIcon.style = AppIconStyle.dark;
    await h.pump(tester, AppRoutes.settings, locale: kArabic);
    expect(find.text('أيقونة التطبيق'), findsOneWidget);
    expect(Directionality.of(tester.element(_choice)), TextDirection.rtl);
    expect(_selected(tester), AppIconStyle.dark);
  });

  testWidgets('fits a narrow phone at the largest text', (tester) async {
    final h = SettingsHarness()..appIcon.style = AppIconStyle.light;
    await h.pump(
      tester,
      AppRoutes.settings,
      size: const Size(360, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(_choice, findsOneWidget);
  });
}
