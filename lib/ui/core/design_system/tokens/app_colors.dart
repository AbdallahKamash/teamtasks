import 'package:material_ui/material_ui.dart';

/// Mistara's colour tokens. Values are specified in `docs/design/IDENTITY.md`
/// and held to its contrast rules by `app_colors_contrast_test.dart`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.surfaceSunken,
    required this.line,
    required this.lineStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.signal,
    required this.signalText,
    required this.signalSubtle,
    required this.onSignal,
    required this.positive,
    required this.positiveSubtle,
    required this.caution,
    required this.cautionSubtle,
    required this.focus,
    required this.scrim,
  });

  /// Screen background.
  final Color canvas;

  /// Sheets, dialogs, menus and the rare card.
  final Color surface;

  /// Fields, chips, skeleton base and pressed rows.
  final Color surfaceSunken;

  /// Hairline rules and resting borders.
  final Color line;

  /// Control borders and unfilled ticks.
  final Color lineStrong;

  /// Ink: titles, body and icons that act.
  final Color textPrimary;

  /// Supporting text.
  final Color textSecondary;

  /// Metadata and placeholders.
  final Color textTertiary;

  /// Vermilion fills and strokes. Only for what needs the reader: overdue,
  /// rejected, very urgent, unread, error, destructive.
  final Color signal;

  /// Signal-coloured text.
  final Color signalText;

  /// Signal banner background.
  final Color signalSubtle;

  /// Text on a [signal] fill.
  final Color onSignal;

  /// Approved, saved, online.
  final Color positive;

  /// Positive banner background.
  final Color positiveSubtle;

  /// Due soon, offline, warnings.
  final Color caution;

  /// Caution banner background.
  final Color cautionSubtle;

  /// The 2 dp focus ring.
  final Color focus;

  /// Behind sheets and dialogs.
  final Color scrim;

  static const light = AppColors(
    canvas: Color(0xFFFBFBF9),
    surface: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF2F2EE),
    line: Color(0xFFE3E3DE),
    lineStrong: Color(0xFF92928A),
    textPrimary: Color(0xFF111110),
    textSecondary: Color(0xFF55554F),
    textTertiary: Color(0xFF6F6F68),
    signal: Color(0xFFD7331A),
    signalText: Color(0xFFC22D16),
    signalSubtle: Color(0xFFFCECE8),
    onSignal: Color(0xFFFFFFFF),
    positive: Color(0xFF1E7A46),
    positiveSubtle: Color(0xFFE7F4EC),
    caution: Color(0xFF8A5200),
    cautionSubtle: Color(0xFFFBF1DC),
    focus: Color(0xFF111110),
    scrim: Color(0x66111110),
  );

  static const dark = AppColors(
    canvas: Color(0xFF0E0E0D),
    surface: Color(0xFF181817),
    surfaceSunken: Color(0xFF212120),
    line: Color(0xFF2B2B28),
    lineStrong: Color(0xFF5F5F59),
    textPrimary: Color(0xFFF4F4F0),
    textSecondary: Color(0xFFB8B8B0),
    textTertiary: Color(0xFF93938B),
    signal: Color(0xFFFF6A4D),
    signalText: Color(0xFFFF7D63),
    signalSubtle: Color(0xFF34140D),
    onSignal: Color(0xFF1A0703),
    positive: Color(0xFF5BD08A),
    positiveSubtle: Color(0xFF10281A),
    caution: Color(0xFFF2B84B),
    cautionSubtle: Color(0xFF2D2208),
    focus: Color(0xFFF4F4F0),
    scrim: Color(0x99000000),
  );

  /// The tokens for [brightness], for code that runs outside a themed context.
  static AppColors of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceSunken,
    Color? line,
    Color? lineStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? signal,
    Color? signalText,
    Color? signalSubtle,
    Color? onSignal,
    Color? positive,
    Color? positiveSubtle,
    Color? caution,
    Color? cautionSubtle,
    Color? focus,
    Color? scrim,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      signal: signal ?? this.signal,
      signalText: signalText ?? this.signalText,
      signalSubtle: signalSubtle ?? this.signalSubtle,
      onSignal: onSignal ?? this.onSignal,
      positive: positive ?? this.positive,
      positiveSubtle: positiveSubtle ?? this.positiveSubtle,
      caution: caution ?? this.caution,
      cautionSubtle: cautionSubtle ?? this.cautionSubtle,
      focus: focus ?? this.focus,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      signal: Color.lerp(signal, other.signal, t)!,
      signalText: Color.lerp(signalText, other.signalText, t)!,
      signalSubtle: Color.lerp(signalSubtle, other.signalSubtle, t)!,
      onSignal: Color.lerp(onSignal, other.onSignal, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      positiveSubtle: Color.lerp(positiveSubtle, other.positiveSubtle, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      cautionSubtle: Color.lerp(cautionSubtle, other.cautionSubtle, t)!,
      focus: Color.lerp(focus, other.focus, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  /// The active colour tokens; falls back to the theme's brightness when the
  /// extension is not registered.
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ?? AppColors.of(theme.brightness);
  }
}
