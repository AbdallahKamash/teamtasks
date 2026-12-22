import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/features/notifications/views/inbox_screen.dart';
import 'package:teamtasks/ui/features/shell/views/app_shell.dart';
import 'package:teamtasks/ui/features/tasks/views/tasks_screen.dart';
import 'package:teamtasks/ui/features/today/views/today_screen.dart';

import '../../../helpers/pump_app.dart';
import '../../../router/router_harness.dart';

/// Counts the widgets that are built again, by type. A first build does not
/// count. Make it before the first pump: it has to see every first build.
class _Rebuilds {
  _Rebuilds() {
    debugOnRebuildDirtyWidget = (element, _) {
      if (_built[element] == null) {
        _built[element] = true;
      } else if (_isWithin(element)) {
        _counts.update(
          '${element.widget.runtimeType}',
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }
    };
  }

  // The flag the callback is given stays false unless rebuilds are printed.
  final _built = Expando<bool>();
  final _counts = <String, int>{};
  Type? _inside;

  bool _isWithin(Element element) {
    if (_inside == null) return false;
    var within = element.widget.runtimeType == _inside;
    element.visitAncestorElements((ancestor) {
      within = within || ancestor.widget.runtimeType == _inside;
      return !within;
    });
    return within;
  }

  Future<Map<String, int>> during(
    Future<void> Function() act, {
    required Type inside,
  }) async {
    _counts.clear();
    _inside = inside;
    await act();
    _inside = null;
    return {..._counts};
  }

  void stop() => debugOnRebuildDirtyWidget = null;
}

void main() {
  testWidgets('switching destinations leaves the others alone', (tester) async {
    final rebuilds = _Rebuilds();
    final h = RouterHarness(user: TestUser());
    await h.pump(tester);
    await h.loadWorkspaces(tester);
    Future<void> go(String label) async {
      await tester.tap(find.bySemanticsLabel(label).last);
      await h.settle(tester);
    }

    // Built once each, before anything is counted.
    for (final label in ['Tasks', 'Inbox', 'Today']) {
      await go(label);
    }
    for (final screen in [TodayScreen, TasksScreen, InboxScreen]) {
      final counts = await rebuilds.during(inside: screen, () async {
        await go('Tasks');
        await go('Inbox');
        await go('Today');
      });
      expect(counts, isEmpty, reason: '$screen');
    }
    // The frame around them is built again, so the count does count.
    expect(
      await rebuilds.during(inside: AppShell, () => go('Tasks')),
      isNotEmpty,
    );
  });

  testWidgets('scrolling builds neither the header nor the rows again', (
    tester,
  ) async {
    final rebuilds = _Rebuilds();
    await tester.pumpApp(
      CustomScrollView(
        slivers: [
          const TTTopBar.large(title: 'Today', subtitle: 'Mon 4 May'),
          for (var s = 0; s < 3; s++)
            SliverMainAxisGroup(
              slivers: [
                TTStickySectionHeader(title: 'Section $s', count: 8),
                SliverList.builder(
                  itemCount: 8,
                  itemBuilder: (_, i) => TTListRow(title: Text('Row $i')),
                ),
              ],
            ),
        ],
      ),
      size: TestSizes.phone,
    );
    final drag = await tester.startGesture(const Offset(200, 500));
    await drag.moveBy(const Offset(0, -30));
    await tester.pump();
    final counts = await rebuilds.during(inside: CustomScrollView, () async {
      for (var i = 0; i < 60; i++) {
        await drag.moveBy(const Offset(0, -4));
        await tester.pump();
      }
    });
    await drag.up();
    final scrolled = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scrolled.position.pixels, greaterThan(200));
    expect(counts, isEmpty);
    rebuilds.stop();
  });
}
