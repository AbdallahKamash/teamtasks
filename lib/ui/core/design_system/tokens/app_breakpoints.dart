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

abstract final class AppBreakpoints {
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
  WindowClass get windowClass =>
      WindowClass.fromWidth(MediaQuery.sizeOf(this).width);
}
