import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/features/tasks/views/task_detail_screen.dart';

import '../../../../helpers/pump_app.dart';
import 'detail_fixtures.dart';

/// A phone long enough to build the whole document.
const kLongPhone = Size(412, 2600);

/// Stands in for the app's router and records where the screen goes.
class RouteLog {
  final visited = <String>[];

  late final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
      GoRoute(
        path: '/tasks',
        builder: (_, _) => const SizedBox.shrink(),
        routes: [
          GoRoute(path: ':id/edit', builder: (_, _) => const SizedBox.shrink()),
        ],
      ),
    ],
    redirect: (_, state) {
      visited.add(state.uri.path);
      return null;
    },
  );
}

extension PumpDetail on WidgetTester {
  Future<void> pumpDetail({
    TaskModel? task,
    Stream<TaskModel?>? tasks,
    WorkspaceContext? context,
    ActionLog? log,
    List<TaskActivity> activity = const [],
    Stream<List<TaskActivity>>? activityStream,
    List<Override> overrides = const [],
    RouteLog? routes,
    bool embedded = false,
    VoidCallback? onClose,
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    bool reducedMotion = false,
    Size size = kLongPhone,
    bool settle = true,
    ValueNotifier<bool>? shown,
  }) {
    Widget screen = TaskDetailScreen(
      taskId: 't1',
      embedded: embedded,
      onClose: onClose,
    );
    if (shown != null) {
      final detail = screen;
      screen = ValueListenableBuilder(
        valueListenable: shown,
        builder: (_, visible, _) => visible ? detail : const Scaffold(),
      );
    }
    if (embedded) screen = Scaffold(body: screen);
    // As in the app: for messages that outlive the screen or its buttons.
    screen = ScaffoldMessenger(key: TTSnackbar.messengerKey, child: screen);
    if (routes != null) {
      addTearDown(routes.router.dispose);
      screen = InheritedGoRouter(goRouter: routes.router, child: screen);
    }
    return pumpApp(
      screen,
      scaffold: false,
      locale: locale,
      brightness: brightness,
      textScale: textScale,
      reducedMotion: reducedMotion,
      size: size,
      settle: settle,
      overrides: [
        ...detailOverrides(
          tasks: tasks ?? Stream.value(task ?? sampleTask()),
          context: context ?? team('lina'),
          log: log ?? ActionLog(),
          activity: activity,
          activityStream: activityStream,
        ),
        ...overrides,
      ],
    );
  }

  /// Opens the menu button [menu] and picks [item].
  Future<void> pick(String menu, String item) async {
    await tap(labelled(menu));
    await pumpAndSettle();
    await tap(find.text(item).last);
    await pumpAndSettle();
  }

  Future<void> tapText(String text) async {
    await tap(find.text(text).last);
    await pumpAndSettle();
  }
}

/// The field with [hint].
Finder field(String hint) =>
    find.ancestor(of: find.text(hint), matching: find.byType(TextField));

/// The icon button named [label].
Finder labelled(String label) => find.byWidgetPredicate(
  (widget) => widget is TTIconButton && widget.label == label,
);
