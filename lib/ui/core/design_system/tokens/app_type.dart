import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_colors.dart';

/// Font families per script. Each falls back to the other, so mixed-script
/// strings render. Geist is one variable font whose weight axis follows
/// `FontWeight`; IBM Plex Sans Arabic is bundled as one file for each of the
/// four weights the type roles use (400, 500, 600 and 700).
abstract final class AppFonts {
  static const String latin = 'Geist';
  static const String arabic = 'IBM Plex Sans Arabic';
}

/// Mistara's seven type roles.
///
/// Arabic is set one point larger with a 1.6 line height and never uses letter
/// spacing. Roles carry a default colour: ink, except [label] (secondary) and
/// [caption] (tertiary).
@immutable
class AppType extends ThemeExtension<AppType> {
  const AppType({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.caption,
  });

  factory AppType.forLocale(Locale locale, AppColors colors) {
    final arabic = locale.languageCode == 'ar';

    TextStyle role(
      double size,
      double line,
      FontWeight weight,
      Color color, {
      double latinSpacing = 0,
    }) {
      return TextStyle(
        fontFamily: arabic ? AppFonts.arabic : AppFonts.latin,
        fontFamilyFallback: [arabic ? AppFonts.latin : AppFonts.arabic],
        fontSize: arabic ? size + 1 : size,
        height: arabic ? 1.6 : line / size,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: weight,
        letterSpacing: arabic ? 0 : latinSpacing,
        color: color,
      );
    }

    return AppType(
      display: role(
        32,
        40,
        FontWeight.w700,
        colors.textPrimary,
        latinSpacing: -0.4,
      ),
      title: role(
        22,
        28,
        FontWeight.w600,
        colors.textPrimary,
        latinSpacing: -0.4,
      ),
      heading: role(17, 24, FontWeight.w600, colors.textPrimary),
      body: role(15, 22, FontWeight.w400, colors.textPrimary),
      bodyStrong: role(15, 22, FontWeight.w600, colors.textPrimary),
      label: role(13, 18, FontWeight.w500, colors.textSecondary),
      caption: role(12, 16, FontWeight.w500, colors.textTertiary),
    );
  }

  /// Expanded screen titles and the Today numerals.
  final TextStyle display;

  /// Sheet and dialog titles, collapsed screen titles.
  final TextStyle title;

  /// Section headings and task titles in detail.
  final TextStyle heading;

  /// Running text and row titles.
  final TextStyle body;

  /// Emphasis and button labels.
  final TextStyle bodyStrong;

  /// Field labels, chips and metadata.
  final TextStyle label;

  /// Timestamps, counters and helper text.
  final TextStyle caption;

  @override
  AppType copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? label,
    TextStyle? caption,
  }) {
    return AppType(
      display: display ?? this.display,
      title: title ?? this.title,
      heading: heading ?? this.heading,
      body: body ?? this.body,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      label: label ?? this.label,
      caption: caption ?? this.caption,
    );
  }

  @override
  AppType lerp(covariant ThemeExtension<AppType>? other, double t) {
    if (other is! AppType) return this;
    return AppType(
      display: TextStyle.lerp(display, other.display, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      heading: TextStyle.lerp(heading, other.heading, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodyStrong: TextStyle.lerp(bodyStrong, other.bodyStrong, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
    );
  }
}

extension AppTypeX on BuildContext {
  /// The active type roles; built from the ambient locale when the extension
  /// is not registered.
  AppType get type =>
      Theme.of(this).extension<AppType>() ??
      AppType.forLocale(
        Localizations.maybeLocaleOf(this) ?? const Locale('en'),
        colors,
      );
}

extension TabularTextStyle on TextStyle {
  /// Equal-width digits, for counts, dates and times.
  TextStyle get tabular => copyWith(
    fontFeatures: [...?fontFeatures, const FontFeature.tabularFigures()],
  );
}
