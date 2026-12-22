import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/router/app_redirect.dart';

/// [path] with the deep link the user came for, if there is one.
String authLocation(BuildContext context, String path) {
  final from = safeFrom(
    GoRouterState.of(context).uri.queryParameters[kFromParameter],
  );
  if (from == null) return path;
  return Uri(path: path, queryParameters: {kFromParameter: from}).toString();
}

/// Back to where the user came from, or to [fallback] when this page was the
/// first one, as after opening its link.
void leaveAuthScreen(BuildContext context, {required String fallback}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(authLocation(context, fallback));
  }
}
