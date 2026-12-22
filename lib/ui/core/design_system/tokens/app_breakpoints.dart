import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_space.dart';

/// Window width classes.
enum WindowClass {
  /// Below 600.
  compact,

  /// 600 to 839.
  medium,

  /// 840 to 1199.
  expanded,

  /// 1200 and wider.
  large;

  factory WindowClass.fromWidth(double width) => switch (width) {
    < 600 => compact,
    < 840 => medium,
    < 1200 => expanded,
    _ => large,
  };
}

/// Where the primary destinations are.
enum NavigationKind {
  /// At the bottom, under the thumb.
  bar,

  /// Icons at the start edge.
  rail,

  /// At the start edge, with the workspace, "New task" and the account.
  sidebar;

  /// By width, except that a short window always gets the rail: a bar would
  /// take a fifth of its height, and a sidebar would not fit in it.
  factory NavigationKind.fromSize(Size size) =>
      size.height < AppBreakpoints.shortHeight
      ? rail
      : switch (WindowClass.fromWidth(size.width)) {
          WindowClass.compact => bar,
          WindowClass.medium => rail,
          WindowClass.expanded || WindowClass.large => sidebar,
        };
}

abstract final class AppBreakpoints {
  /// Below this height a window counts as short, as a phone on its side does.
  static const double shortHeight = 480;

  static const double contentMaxWidth = 1200;
  static const double readingMaxWidth = 720;

  /// The start and end page margin for the current window.
  static double margin(BuildContext context) => switch (context.windowClass) {
    WindowClass.compact => AppSpace.x5,
    WindowClass.medium => AppSpace.x6,
    WindowClass.expanded || WindowClass.large => AppSpace.x8,
  };
}

extension WindowClassX on BuildContext {
  /// The navigation of the current window. The size of the window, not of what
  /// is free: the keyboard must not move the navigation.
  NavigationKind get navigationKind =>
      NavigationKind.fromSize(MediaQuery.sizeOf(this));

  WindowClass get windowClass =>
      WindowClass.fromWidth(MediaQuery.sizeOf(this).width);
}
