import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/services/validation_service.dart';

/// Circular avatar that safely loads an HTTP(S) image URL and falls back to
/// the user's or workspace's initial without throwing image exceptions.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 22,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String name;
  final String? imageUrl;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;

  String get _initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '؟';
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = backgroundColor ?? scheme.primaryContainer;
    final fg = foregroundColor ?? scheme.onPrimaryContainer;
    final size = radius * 2;
    final hasValidUrl =
        imageUrl != null && ValidationService.isValidHttpUrl(imageUrl!);

    final fallback = Center(
      child: Text(
        _initial,
        style: TextStyle(
          fontSize: radius * 0.8,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );

    return Semantics(
      label: name.isNotEmpty ? name : 'صورة رمزية',
      image: hasValidUrl,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        clipBehavior: Clip.antiAlias,
        child: hasValidUrl
            ? Image.network(
                imageUrl!.trim(),
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : fallback,
      ),
    );
  }
}
