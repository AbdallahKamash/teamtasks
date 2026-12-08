import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

/// Circular avatar that safely loads an HTTP(S) image URL with reserved bounds,
/// a calm loading placeholder, smooth fade-in, and monogram / broken-icon fallback.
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

  String _initialFor(BuildContext context) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
      return context.l10n.avatarFallbackInitial;
    }
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final semantic = Theme.of(context).extension<AppSemanticColors>();
    final bg = backgroundColor ?? scheme.primaryContainer;
    final fg = foregroundColor ?? scheme.onPrimaryContainer;
    final loadingBg = semantic?.surfaceSubtle ?? scheme.surfaceContainerHighest;
    final size = radius * 2;
    final hasValidUrl =
        imageUrl != null && ValidationService.isValidHttpUrl(imageUrl!);
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final cachePx = (size * dpr).round().clamp(32, 512);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final monogramFallback = Center(
      child: Text(
        _initialFor(context),
        style: TextStyle(
          fontSize: radius * 0.8,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );

    final brokenFallback = Center(
      child: Icon(
        Icons.broken_image_outlined,
        size: radius * 0.85,
        color: fg.withValues(alpha: 0.72),
      ),
    );

    return Semantics(
      label: name.trim().isNotEmpty ? name.trim() : l10n.avatarDefaultLabel,
      image: hasValidUrl,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: hasValidUrl ? loadingBg : bg,
          shape: BoxShape.circle,
        ),
        clipBehavior: Clip.antiAlias,
        child: hasValidUrl
            ? Image.network(
                imageUrl!.trim(),
                width: size,
                height: size,
                cacheWidth: cachePx,
                cacheHeight: cachePx,
                fit: BoxFit.cover,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || reduceMotion) {
                    return frame != null ? child : const SizedBox.expand();
                  }
                  return AnimatedOpacity(
                    opacity: frame != null ? 1 : 0,
                    duration: AppDurations.fast,
                    curve: Curves.easeOut,
                    child: child,
                  );
                },
                errorBuilder: (_, _, _) => brokenFallback,
              )
            : monogramFallback,
      ),
    );
  }
}
