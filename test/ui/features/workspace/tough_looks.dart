import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';

typedef ToughLook = ({
  String name,
  Size size,
  double scale,
  double keyboard,
  Locale locale,
});

/// The windows a screen has the hardest time in, and one of each width class.
/// The keyboard only counts where there is a field.
const kToughLooks = <ToughLook>[
  (
    name: 'English at 200% on a small phone',
    size: TestSizes.smallPhone,
    scale: 2,
    keyboard: 300,
    locale: kEnglish,
  ),
  (
    name: 'Arabic at 200% on a small phone',
    size: TestSizes.smallPhone,
    scale: 2,
    keyboard: 300,
    locale: kArabic,
  ),
  (
    name: 'a phone on its side',
    size: Size(740, 360),
    scale: 1,
    keyboard: 190,
    locale: kEnglish,
  ),
  (
    name: '600 wide',
    size: Size(600, 900),
    scale: 1,
    keyboard: 0,
    locale: kEnglish,
  ),
  (
    name: '840 wide',
    size: Size(840, 1180),
    scale: 1,
    keyboard: 0,
    locale: kArabic,
  ),
  (
    name: '1200 wide',
    size: Size(1200, 800),
    scale: 1,
    keyboard: 0,
    locale: kEnglish,
  ),
];

extension ToughLooks on WidgetTester {
  void openKeyboard(double height) {
    view.viewInsets = FakeViewPadding(bottom: height);
    addTearDown(view.resetViewInsets);
  }

  /// [target] can be scrolled to and touched above the keyboard.
  Future<void> expectReachable(Finder target, ToughLook look) async {
    await ensureVisible(target);
    await pump(const Duration(milliseconds: 300));
    expectNoLayoutErrors(this);
    expect(target.hitTestable(), findsOneWidget);
    expect(
      getCenter(target).dy,
      lessThan(look.size.height - view.viewInsets.bottom),
    );
  }

  /// Tab goes through the page from the top down, and has [stops] stops at
  /// least.
  Future<void> expectTabFollowsReading({required int stops}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await pump();
    final seen = <FocusNode>[];
    var bottom = double.negativeInfinity;
    for (var i = 0; i < 20; i++) {
      await sendKeyEvent(LogicalKeyboardKey.tab);
      await pump(const Duration(milliseconds: 300));
      final node = FocusManager.instance.primaryFocus!;
      if (seen.contains(node)) break;
      seen.add(node);
      // Side by side counts as in order.
      expect(node.rect.bottom, greaterThan(bottom - 1), reason: '$node');
      bottom = node.rect.center.dy;
    }
    expect(seen.length, greaterThanOrEqualTo(stops));
  }
}
