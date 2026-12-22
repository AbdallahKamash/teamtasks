import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';

/// Drives the app without sleeping: every action first waits for its target.
///
/// `pumpAndSettle` is of no use here. A skeleton or a spinner never comes to
/// rest, and answers from Firestore arrive when they arrive.
class AppDriver {
  AppDriver(this.tester, {Future<void> Function()? tick})
    : _tick = tick ?? (() => tester.pump(_frame)) {
    // A tap that lands on a snackbar or the curtain must not pass for a tap.
    WidgetController.hitTestWarningShouldBeFatal = true;
  }

  static const _frame = Duration(milliseconds: 100);
  static const _ticksPerSecond = 10;
  static const defaultTimeout = Duration(seconds: 20);

  final WidgetTester tester;

  /// Lets about a tenth of a second pass. Widget tests replace it, because
  /// theirs have a clock that stands still.
  final Future<void> Function() _tick;

  Future<void> pumpFor(Duration duration) async {
    for (var i = 0; i < _ticks(duration); i++) {
      await _tick();
    }
  }

  /// Counts ticks rather than time, so that it also works with a fake clock.
  static int _ticks(Duration duration) =>
      (duration.inMilliseconds * _ticksPerSecond / 1000).ceil();

  /// Pumps until [condition] holds. Fails with [reason] and what is on screen.
  Future<void> pumpUntil(
    bool Function() condition, {
    required String reason,
    Duration timeout = defaultTimeout,
  }) async {
    for (var i = 0; i < _ticks(timeout); i++) {
      if (condition()) return;
      await _tick();
    }
    if (condition()) return;
    fail(
      '$reason, not even after ${timeout.inSeconds} s.\n'
      'On screen: ${_visibleTexts().join(' | ')}',
    );
  }

  Future<void> pumpUntilFound(
    Finder finder, {
    Duration timeout = defaultTimeout,
  }) => pumpUntil(
    () => finder.evaluate().isNotEmpty,
    reason: 'Not found: $finder',
    timeout: timeout,
  );

  Future<void> pumpUntilGone(
    Finder finder, {
    Duration timeout = defaultTimeout,
  }) => pumpUntil(
    () => finder.evaluate().isEmpty,
    reason: 'Still there: $finder',
    timeout: timeout,
  );

  /// Waits until [finder] can be touched and stands still, then taps it.
  Future<void> tap(Finder finder, {Duration timeout = defaultTimeout}) async {
    final target = finder.hitTestable();
    // A page or sheet that is still sliding in would be missed, and what a
    // closing keyboard or a bar passes over cannot be touched for a moment.
    for (var attempt = 0; ; attempt++) {
      await pumpUntilFound(target, timeout: timeout);
      var before = tester.getCenter(target.first);
      var still = false;
      for (var i = 0; i < _ticksPerSecond && !still; i++) {
        await _tick();
        if (target.evaluate().isEmpty) break;
        final now = tester.getCenter(target.first);
        still = now == before;
        before = now;
      }
      if (still) break;
      if (attempt == 9) fail('Never stood still to be tapped: $finder');
    }
    await tester.tap(target.first);
    await _tick();
  }

  /// Replaces the text of the field called [label].
  Future<void> enterText(String label, String text) async {
    final field = fieldNamed(label);
    await scrollTo(field);
    await tester.enterText(field, text);
    await _tick();
  }

  /// Takes the focus from the field being typed in and waits for the keyboard
  /// to leave: it covers what is at the bottom of the page.
  Future<void> hideKeyboard() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await _tick();
    await pumpUntil(
      () => tester.view.viewInsets.bottom == 0,
      reason: 'The keyboard stays open',
    );
  }

  /// Scrolls the page until [finder] can be touched. Rows further away have
  /// not been built yet, and some are still to arrive from the server, so this
  /// goes down and up again until the time is over.
  Future<void> scrollTo(Finder finder) async {
    final target = finder.hitTestable();
    final page = _page.hitTestable();
    var step = 250.0;
    await pumpUntil(() {
      if (target.evaluate().isNotEmpty) return true;
      if (page.evaluate().isEmpty) return false;
      // The last one is on top: a sheet, say, over the page it belongs to.
      final position = tester.state<ScrollableState>(page.last).position;
      final next = (position.pixels + step).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (next == position.pixels) {
        step = -step;
      } else {
        position.jumpTo(next);
      }
      return false;
    }, reason: 'Not found by scrolling: $finder');
  }

  /// What scrolls up and down, other than the text inside a field.
  static final _page = find.byElementPredicate((element) {
    final widget = element.widget;
    return widget is Scrollable &&
        widget.axisDirection == AxisDirection.down &&
        element.findAncestorWidgetOfExactType<EditableText>() == null;
  }, description: 'a page that scrolls');

  Iterable<String> _visibleTexts() => find
      .byType(Text)
      .hitTestable()
      .evaluate()
      .map((e) => (e.widget as Text).data)
      .nonNulls;

  static Finder button(String label) => find.widgetWithText(TTButton, label);

  /// `find.byTooltip` misses these: it asks for the semantics of a tooltip,
  /// which this button leaves out because its label says the same.
  static Finder iconButton(String label) => find.byWidgetPredicate(
    (widget) => widget is TTIconButton && widget.label == label,
    description: 'the icon button "$label"',
  );

  /// Text fields carry their name for screen readers, whether or not it is
  /// also drawn above them.
  static Finder fieldNamed(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == label,
      description: 'a field named "$label"',
    ),
    matching: find.byType(TextField),
  );
}
