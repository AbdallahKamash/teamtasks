import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  late BuildContext context;
  final host = Builder(
    builder: (c) {
      context = c;
      return const SizedBox.expand();
    },
  );

  Future<void> pumpHost(
    WidgetTester tester, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
  }) => tester.pumpApp(
    host,
    locale: locale,
    brightness: brightness,
    textScale: textScale,
    size: size,
  );

  /// Lets the current snackbar time out and the next one, if any, enter.
  Future<void> outlast(WidgetTester tester, Duration duration) async {
    await tester.pump(duration);
    await tester.pumpAndSettle();
  }

  for (final c in kThemeMatrix) {
    testWidgets('every tone lays out and meets the guidelines: ${c.name}', (
      tester,
    ) async {
      for (final tone in TTSnackTone.values) {
        await pumpHost(tester, locale: c.locale, brightness: c.brightness);
        TTSnackbar.show(
          context,
          c.locale == kArabic ? 'نُقلت المهمة' : 'Task moved',
          tone: tone,
          actionLabel: c.locale == kArabic ? 'تراجع' : 'Undo',
          onAction: () {},
        );
        await tester.pumpAndSettle();
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('Arabic at 200% on a small phone does not overflow', (
    tester,
  ) async {
    await pumpHost(
      tester,
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    TTSnackbar.undo(context, 'نُقلت المهمة إلى قائمة المكتملة', onUndo: () {});
    await tester.pumpAndSettle();
    expectNoLayoutErrors(tester);
    expect(find.text('تراجع'), findsOne);
  });

  testWidgets('messages queue and show one at a time', (tester) async {
    await pumpHost(tester);
    TTSnackbar.success(context, 'First');
    TTSnackbar.error(context, 'Second');
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOne);
    expect(find.text('Second'), findsNothing);

    await outlast(tester, const Duration(seconds: 4));
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOne);

    await outlast(tester, const Duration(seconds: 6));
    expect(find.text('Second'), findsNothing);
  });

  testWidgets('Undo fires once and closes the snackbar', (tester) async {
    await pumpHost(tester);
    var undone = 0;
    TTSnackbar.undo(context, 'Moved', onUndo: () => undone++);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.tap(find.text('Undo'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Moved'), findsNothing);
  });

  testWidgets('a snackbar with an action lasts longer but does time out', (
    tester,
  ) async {
    await pumpHost(tester);
    TTSnackbar.undo(context, 'Moved', onUndo: () {});
    TTSnackbar.success(context, 'Next');
    await tester.pumpAndSettle();
    await outlast(tester, const Duration(seconds: 5));
    expect(find.text('Moved'), findsOne);
    await outlast(tester, const Duration(seconds: 3));
    expect(find.text('Moved'), findsNothing);
    expect(find.text('Next'), findsOne);
  });

  testWidgets('a swipe dismisses it', (tester) async {
    await pumpHost(tester);
    TTSnackbar.success(context, 'Saved');
    await tester.pumpAndSettle();
    await tester.drag(find.text('Saved'), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('is a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHost(tester);
    TTSnackbar.success(context, 'Saved');
    await tester.pumpAndSettle();
    expect(
      find.semantics.byPredicate((node) => node.flagsCollection.isLiveRegion),
      findsOne,
    );
    handle.dispose();
  });

  testWidgets('announces each message once where announcements work', (
    tester,
  ) async {
    final announced = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final map = message! as Map<Object?, Object?>;
        if (map['type'] == 'announce') {
          announced.add((map['data']! as Map<Object?, Object?>)['message']);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await tester.pumpApp(
      Builder(
        builder: (outer) => MediaQuery(
          data: MediaQuery.of(outer).copyWith(supportsAnnounce: true),
          // Two scaffolds side by side both build the snackbar.
          child: Row(
            children: [
              Expanded(child: Scaffold(body: host)),
              const Expanded(child: Scaffold()),
            ],
          ),
        ),
      ),
      scaffold: false,
      size: TestSizes.desktop,
    );
    TTSnackbar.success(context, 'Saved');
    TTSnackbar.success(context, 'Queued');
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNWidgets(2));
    expect(announced, ['Saved']);
  });

  testWidgets('without the key installed, showGlobal reports failure', (
    tester,
  ) async {
    await pumpHost(tester);
    expect(TTSnackbar.showGlobal('Lost'), isFalse);
  });

  testWidgets('the global key shows a message without a context, in the '
      'colours of the current theme, and keeps it across navigation', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: TTSnackbar.messengerKey,
        navigatorKey: navigator,
        localizationsDelegates: kAppLocalizationDelegates,
        theme: AppTheme.dark(kEnglish),
        home: const Scaffold(),
      ),
    );
    expect(
      TTSnackbar.showGlobal('Sync failed', tone: TTSnackTone.error),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('Sync failed')).style!.color,
      AppColors.dark.onSignal,
    );

    navigator.currentState!
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold()))
        .ignore();
    await tester.pumpAndSettle();
    expect(find.text('Sync failed'), findsOne);
  });
}
