import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A blank page. The router leaves `/` at once; only signing out rests here,
/// behind the curtain, while the signed-in screens are disposed.
class LaunchScreen extends StatelessWidget {
  const LaunchScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.colors.canvas, child: const SizedBox.expand());
}
