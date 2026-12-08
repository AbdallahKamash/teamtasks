import 'package:material_ui/material_ui.dart';

/// Consistent, RTL-aware AppBar back button with >=48dp hit area and tooltip.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isApple =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    return IconButton(
      tooltip: 'رجوع',
      icon: Icon(
        isApple ? Icons.arrow_back_ios_new_rounded : Icons.arrow_back_rounded,
      ),
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
  }
}
