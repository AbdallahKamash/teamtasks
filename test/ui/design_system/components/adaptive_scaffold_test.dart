import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/adaptive_scaffold.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  const medium = Size(700, 900);

  List<AdaptiveDestination> destinations(Locale locale) {
    String s(String en, String ar) => locale == kArabic ? ar : en;
    return [
      AdaptiveDestination(
        label: s('Today', 'اليوم'),
        icon: AppIcons.today,
        selectedIcon: AppIcons.todaySelected,
      ),
      AdaptiveDestination(
        label: s('Tasks', 'المهام'),
        icon: AppIcons.tasks,
        selectedIcon: AppIcons.tasksSelected,
      ),
      AdaptiveDestination(
        label: s('Inbox', 'الوارد'),
        icon: AppIcons.inbox,
        selectedIcon: AppIcons.inboxSelected,
        badgeCount: 120,
      ),
      AdaptiveDestination(
        label: s('Workspace', 'مساحة العمل'),
        icon: AppIcons.workspace,
        selectedIcon: AppIcons.workspaceSelected,
      ),
    ];
  }

  Widget scaffold({
    Locale locale = kEnglish,
    int index = 0,
    ValueChanged<int>? onSelected,
    Widget? body,
    Widget? banner,
    VoidCallback? onFooter,
  }) => AdaptiveScaffold(
    destinations: destinations(locale),
    index: index,
    onDestinationSelected: onSelected ?? (_) {},
    sidebarHeader: const TTListRow(
      title: Text('Al Noor'),
      margin: AdaptiveScaffold.sidebarMargin,
    ),
    sidebarFooter: TTListRow(
      title: const Text('Sara'),
      onTap: onFooter,
      margin: AdaptiveScaffold.sidebarMargin,
    ),
    banner: banner,
    body: body ?? const SizedBox.expand(key: Key('body')),
  );

  Rect body(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('body')));

  for (final c in kThemeMatrix) {
    for (final size in [TestSizes.phone, medium, TestSizes.desktop]) {
      testWidgets('lays out and meets the guidelines at ${size.width}: '
          '${c.name}', (tester) async {
        await tester.pumpApp(
          scaffold(locale: c.locale),
          locale: c.locale,
          brightness: c.brightness,
          size: size,
          scaffold: false,
        );
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
      });
    }
  }

  testWidgets('Arabic at 200% does not overflow at any width', (tester) async {
    for (final size in [TestSizes.smallPhone, medium, TestSizes.desktop]) {
      await tester.pumpApp(
        scaffold(locale: kArabic),
        locale: kArabic,
        textScale: 2,
        size: size,
        scaffold: false,
      );
      expectNoLayoutErrors(tester);
    }
  });

  testWidgets('is a bar, then a rail, then a sidebar', (tester) async {
    await tester.pumpApp(scaffold(), size: TestSizes.phone, scaffold: false);
    expect(body(tester).width, TestSizes.phone.width);
    expect(
      tester.getTopLeft(find.text('Tasks')).dy,
      greaterThan(body(tester).bottom),
    );
    expect(find.text('Al Noor'), findsNothing);

    await tester.pumpApp(scaffold(), size: medium, scaffold: false);
    // One more for the hairline.
    expect(body(tester).left, AdaptiveScaffold.railWidth);
    expect(body(tester).height, medium.height);
    expect(find.text('Al Noor'), findsNothing);

    await tester.pumpApp(scaffold(), size: TestSizes.desktop, scaffold: false);
    expect(body(tester).left, AdaptiveScaffold.sidebarWidth);
    expect(find.text('Al Noor'), findsOne);
    expect(find.text('Sara'), findsOne);
  });

  testWidgets('the side navigation is on the right in Arabic', (tester) async {
    await tester.pumpApp(
      scaffold(locale: kArabic),
      locale: kArabic,
      size: medium,
      scaffold: false,
    );
    expect(body(tester).left, 0);
    expect(body(tester).right, medium.width - AdaptiveScaffold.railWidth);
  });

  testWidgets('reports selection at every width', (tester) async {
    final handle = tester.ensureSemantics();
    for (final size in [TestSizes.phone, medium, TestSizes.desktop]) {
      final selected = <int>[];
      await tester.pumpApp(
        scaffold(index: 1, onSelected: selected.add),
        size: size,
        scaffold: false,
      );
      await tester.tap(find.text('Inbox'));
      expect(selected, [2]);
      expect(find.byIcon(AppIcons.tasksSelected), findsOne);
      expect(
        find.semantics.byLabel('Tasks').evaluate().single,
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        find.semantics.byLabel('Inbox').evaluate().single,
        isSemantics(isSelected: false, value: '120 new'),
      );
      expect(find.text('99+'), findsOne);
    }
    handle.dispose();
  });

  testWidgets('the body keeps its state across breakpoints', (tester) async {
    const field = Material(child: TextField());
    await tester.pumpApp(
      scaffold(body: field),
      size: TestSizes.phone,
      scaffold: false,
    );
    await tester.enterText(find.byType(TextField), 'half-written');
    for (final size in [medium, TestSizes.desktop, TestSizes.phone]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(find.text('half-written'), findsOne);
    }
  });

  testWidgets('the banner takes the status bar inset from the body', (
    tester,
  ) async {
    late EdgeInsets padding;
    final probe = Builder(
      builder: (context) {
        padding = MediaQuery.paddingOf(context);
        return const SizedBox.expand(key: Key('body'));
      },
    );
    tester.view.padding = const FakeViewPadding(top: 40, bottom: 30);
    await tester.pumpApp(
      scaffold(body: probe),
      size: TestSizes.phone,
      scaffold: false,
    );
    expect(padding.top, 40);
    expect(padding.bottom, 0);
    expect(body(tester).top, 0);

    await tester.pumpApp(
      scaffold(
        body: probe,
        banner: const SizedBox(key: Key('banner'), height: 48),
      ),
      size: TestSizes.phone,
      scaffold: false,
    );
    expect(tester.getTopLeft(find.byKey(const Key('banner'))).dy, 40);
    expect(padding.top, 0);
    expect(body(tester).top, 88);
  });

  testWidgets('caps the body at the content width', (tester) async {
    await tester.pumpApp(
      scaffold(),
      size: const Size(1920, 1000),
      scaffold: false,
    );
    expect(body(tester).width, AppBreakpoints.contentMaxWidth);
  });

  testWidgets('a snackbar lines up with the body and leaves the side '
      'navigation usable', (tester) async {
    late BuildContext inside;
    var opened = 0;
    await tester.pumpApp(
      scaffold(
        onFooter: () => opened++,
        body: Builder(
          builder: (context) {
            inside = context;
            return const SizedBox.expand();
          },
        ),
      ),
      size: TestSizes.desktop,
      scaffold: false,
    );
    TTSnackbar.success(inside, 'Saved');
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byIcon(AppIcons.check)).dx,
      greaterThan(AdaptiveScaffold.sidebarWidth + AppSpace.x8),
    );
    // The profile row is level with the snackbar.
    await tester.tap(find.text('Sara'));
    expect(opened, 1);
  });

  testWidgets('icons stay level at 200% when one label wraps', (tester) async {
    await tester.pumpApp(
      scaffold(locale: kArabic),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
      scaffold: false,
    );
    final tops = {
      for (final icon in [
        AppIcons.todaySelected,
        AppIcons.tasks,
        AppIcons.inbox,
        AppIcons.workspace,
      ])
        tester.getTopLeft(find.byIcon(icon)).dy,
    };
    expect(tops, hasLength(1));
  });
}
