import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// The app's Material themes, built only from the Mistara tokens.
///
/// Nothing is raised at rest; overlays carry one soft shadow plus the scrim.
/// Primary actions are ink, and the signal colour appears only as `error`.
abstract final class AppTheme {
  static ThemeData light(Locale locale) => _build(Brightness.light, locale);

  static ThemeData dark(Locale locale) => _build(Brightness.dark, locale);

  static const double _minTarget = 48;
  static const double _overlayElevation = 8;
  static const double _strokeWidth = 1;
  static const double _focusWidth = 2;

  static ThemeData _build(Brightness brightness, Locale locale) {
    final colors = AppColors.of(brightness);
    final type = AppType.forLocale(locale, colors);
    final scheme = _colorScheme(brightness, colors);
    final overlayShadow = scheme.shadow.withValues(alpha: 0.24);
    final iconTheme = IconThemeData(
      color: colors.textPrimary,
      size: AppIconSizes.lg,
    );
    const dialogShape = RoundedRectangleBorder(
      borderRadius: AppShape.dialogRadius,
    );
    final menuShape = RoundedRectangleBorder(
      borderRadius: AppShape.containerRadius,
      side: BorderSide(color: colors.line),
    );

    return ThemeData(
      brightness: brightness,
      fontFamily: type.body.fontFamily,
      fontFamilyFallback: type.body.fontFamilyFallback,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      dividerColor: colors.line,
      disabledColor: colors.textTertiary,
      hintColor: colors.textTertiary,
      hoverColor: _tint(colors, 0.04),
      highlightColor: _tint(colors, 0.06),
      splashColor: _tint(colors, 0.06),
      focusColor: _tint(colors, 0.10),
      textTheme: _textTheme(type),
      iconTheme: iconTheme,
      extensions: [colors, type],
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.canvas,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: AppSpace.x5,
        titleTextStyle: type.title,
        toolbarTextStyle: type.body,
        iconTheme: iconTheme,
        actionsIconTheme: iconTheme,
        systemOverlayStyle: _systemOverlay(brightness, colors),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppShape.containerRadius,
          side: BorderSide(color: colors.line),
        ),
      ),
      inputDecorationTheme: _inputTheme(colors, type),
      filledButtonTheme: FilledButtonThemeData(
        style: _solidButton(colors, type),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _solidButton(colors, type),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _quietButton(colors, type).copyWith(
          side: _focusableSide(
            colors,
            rest: BorderSide(color: colors.lineStrong),
            disabled: BorderSide(color: colors.line),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: _quietButton(colors, type)),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.square(_minTarget)),
          iconSize: const WidgetStatePropertyAll(AppIconSizes.lg),
          foregroundColor: _enabledOr(colors.textPrimary, colors.textTertiary),
          overlayColor: _overlay(colors.textPrimary),
          side: _focusableSide(colors),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppShape.controlRadius),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.textPrimary,
        foregroundColor: colors.canvas,
        mouseCursor: WidgetStateMouseCursor.clickable,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        // The corners of every other button.
        shape: const RoundedRectangleBorder(
          borderRadius: AppShape.controlRadius,
        ),
        sizeConstraints: const BoxConstraints.tightFor(
          width: AppSpace.x14,
          height: AppSpace.x14,
        ),
        extendedTextStyle: type.bodyStrong,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          minimumSize: const WidgetStatePropertyAll(Size(0, _minTarget)),
          textStyle: WidgetStatePropertyAll(type.label),
          backgroundColor: _selectedOr(colors.textPrimary, Colors.transparent),
          foregroundColor: _selectedOr(colors.canvas, colors.textPrimary),
          side: WidgetStatePropertyAll(BorderSide(color: colors.lineStrong)),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppShape.controlRadius),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceSunken,
        selectedColor: colors.textPrimary,
        secondarySelectedColor: colors.textPrimary,
        disabledColor: colors.surfaceSunken,
        checkmarkColor: colors.canvas,
        deleteIconColor: colors.textSecondary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        pressElevation: 0,
        side: BorderSide(color: colors.line),
        shape: const RoundedRectangleBorder(
          borderRadius: AppShape.controlRadius,
        ),
        // Chips resolve the label's colour against their state.
        labelStyle: type.label.copyWith(
          color: WidgetStateColor.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return colors.textTertiary;
            }
            return states.contains(WidgetState.selected)
                ? colors.canvas
                : colors.textPrimary;
          }),
        ),
        secondaryLabelStyle: type.label.copyWith(color: colors.canvas),
        iconTheme: IconThemeData(
          color: colors.textPrimary,
          size: AppIconSizes.sm,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        modalBackgroundColor: colors.surface,
        modalBarrierColor: colors.scrim,
        surfaceTintColor: Colors.transparent,
        shadowColor: overlayShadow,
        elevation: 0,
        modalElevation: _overlayElevation,
        showDragHandle: true,
        dragHandleColor: colors.lineStrong,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(borderRadius: AppShape.sheetRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        barrierColor: colors.scrim,
        surfaceTintColor: Colors.transparent,
        shadowColor: overlayShadow,
        elevation: _overlayElevation,
        shape: dialogShape,
        iconColor: colors.textPrimary,
        titleTextStyle: type.title,
        contentTextStyle: type.body,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: overlayShadow,
        elevation: _overlayElevation,
        shape: dialogShape,
        dividerColor: colors.line,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: colors.surface,
        elevation: _overlayElevation,
        shape: dialogShape,
        dialBackgroundColor: colors.surfaceSunken,
      ),
      popupMenuTheme: PopupMenuThemeData(
        mouseCursor: WidgetStateMouseCursor.clickable,
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: overlayShadow,
        elevation: _overlayElevation,
        shape: menuShape,
        textStyle: type.body,
        labelTextStyle: WidgetStatePropertyAll(type.body),
        iconColor: colors.textPrimary,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(colors.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shadowColor: WidgetStatePropertyAll(overlayShadow),
          elevation: const WidgetStatePropertyAll(_overlayElevation),
          shape: WidgetStatePropertyAll(menuShape),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: Colors.transparent,
        overlayColor: _overlay(colors.textPrimary),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => _navLabel(
            colors,
            type,
            selected: states.contains(WidgetState.selected),
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) =>
              _navIcon(colors, selected: states.contains(WidgetState.selected)),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.canvas,
        elevation: 0,
        useIndicator: false,
        indicatorColor: Colors.transparent,
        selectedIconTheme: _navIcon(colors, selected: true),
        unselectedIconTheme: _navIcon(colors, selected: false),
        selectedLabelTextStyle: _navLabel(colors, type, selected: true),
        unselectedLabelTextStyle: _navLabel(colors, type, selected: false),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        scrimColor: colors.scrim,
        shadowColor: overlayShadow,
        elevation: _overlayElevation,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.textPrimary,
        unselectedLabelColor: colors.textSecondary,
        labelStyle: type.bodyStrong,
        unselectedLabelStyle: type.body,
        indicatorColor: colors.textPrimary,
        dividerColor: colors.line,
        overlayColor: _overlay(colors.textPrimary),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.textPrimary,
        textColor: colors.textPrimary,
        selectedColor: colors.textPrimary,
        selectedTileColor: colors.surfaceSunken,
        titleTextStyle: type.body,
        subtitleTextStyle: type.label,
        leadingAndTrailingTextStyle: type.label,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return colors.canvas;
          return states.contains(WidgetState.disabled)
              ? colors.lineStrong
              : colors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (!states.contains(WidgetState.selected)) {
            return colors.surfaceSunken;
          }
          return states.contains(WidgetState.disabled)
              ? colors.lineStrong
              : colors.textPrimary;
        }),
        trackOutlineColor: _selectedOr(Colors.transparent, colors.lineStrong),
        trackOutlineWidth: const WidgetStatePropertyAll(_strokeWidth),
        overlayColor: _overlay(colors.textPrimary),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (!states.contains(WidgetState.selected)) return Colors.transparent;
          return states.contains(WidgetState.disabled)
              ? colors.lineStrong
              : colors.textPrimary;
        }),
        checkColor: WidgetStatePropertyAll(colors.canvas),
        overlayColor: _overlay(colors.textPrimary),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return BorderSide.none;
          return BorderSide(
            color: states.contains(WidgetState.error)
                ? colors.signal
                : colors.lineStrong,
            width: _focusWidth,
          );
        }),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpace.x1)),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: _selectedOr(colors.textPrimary, colors.lineStrong),
        overlayColor: _overlay(colors.textPrimary),
      ),
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: _strokeWidth,
        space: _strokeWidth,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.textPrimary,
        contentTextStyle: type.body.copyWith(color: colors.canvas),
        actionTextColor: colors.canvas,
        closeIconColor: colors.canvas,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: AppShape.containerRadius,
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.textPrimary,
          borderRadius: AppShape.controlRadius,
        ),
        textStyle: type.caption.copyWith(color: colors.canvas),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.x2,
          vertical: AppSpace.x1,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.textPrimary,
        linearTrackColor: colors.line,
        circularTrackColor: Colors.transparent,
        refreshBackgroundColor: colors.surface,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: colors.signal,
        textColor: colors.onSignal,
        textStyle: type.caption.tabular,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.textPrimary,
        selectionColor: _tint(colors, 0.20),
        selectionHandleColor: colors.textPrimary,
      ),
      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(AppShape.pill),
        thickness: const WidgetStatePropertyAll(AppSpace.x1),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged);
          return active ? colors.textSecondary : colors.lineStrong;
        }),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(
            backgroundColor: colors.canvas,
          ),
          TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: const CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ColorScheme _colorScheme(Brightness brightness, AppColors c) {
    final isDark = brightness == Brightness.dark;
    return ColorScheme(
      brightness: brightness,
      primary: c.textPrimary,
      onPrimary: c.canvas,
      primaryContainer: c.surfaceSunken,
      onPrimaryContainer: c.textPrimary,
      primaryFixed: c.surfaceSunken,
      primaryFixedDim: c.line,
      onPrimaryFixed: c.textPrimary,
      onPrimaryFixedVariant: c.textSecondary,
      secondary: c.textSecondary,
      onSecondary: c.canvas,
      secondaryContainer: c.surfaceSunken,
      onSecondaryContainer: c.textPrimary,
      secondaryFixed: c.surfaceSunken,
      secondaryFixedDim: c.line,
      onSecondaryFixed: c.textPrimary,
      onSecondaryFixedVariant: c.textSecondary,
      tertiary: c.textSecondary,
      onTertiary: c.canvas,
      tertiaryContainer: c.surfaceSunken,
      onTertiaryContainer: c.textPrimary,
      tertiaryFixed: c.surfaceSunken,
      tertiaryFixedDim: c.line,
      onTertiaryFixed: c.textPrimary,
      onTertiaryFixedVariant: c.textSecondary,
      error: c.signal,
      onError: c.onSignal,
      errorContainer: c.signalSubtle,
      onErrorContainer: c.signalText,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      // Dim is the darker end and bright the lighter end in both themes.
      surfaceDim: isDark ? c.canvas : c.surfaceSunken,
      surfaceBright: isDark ? c.surfaceSunken : c.surface,
      surfaceContainerLowest: isDark ? c.canvas : c.surface,
      surfaceContainerLow: isDark ? c.surface : c.canvas,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceSunken,
      surfaceContainerHighest: c.surfaceSunken,
      outline: c.lineStrong,
      outlineVariant: c.line,
      shadow: Colors.black,
      scrim: c.scrim,
      inverseSurface: c.textPrimary,
      onInverseSurface: c.canvas,
      inversePrimary: c.canvas,
      surfaceTint: Colors.transparent,
    );
  }

  /// Fills all fifteen Material slots from the seven roles, so no Material
  /// default size or spacing shows through.
  static TextTheme _textTheme(AppType t) => TextTheme(
    displayLarge: t.display,
    displayMedium: t.display,
    displaySmall: t.display,
    headlineLarge: t.display,
    headlineMedium: t.title,
    headlineSmall: t.title,
    titleLarge: t.title,
    titleMedium: t.heading,
    titleSmall: t.bodyStrong,
    bodyLarge: t.body,
    bodyMedium: t.body,
    bodySmall: t.caption,
    labelLarge: t.bodyStrong,
    labelMedium: t.label,
    labelSmall: t.caption,
  );

  static SystemUiOverlayStyle _systemOverlay(
    Brightness brightness,
    AppColors colors,
  ) {
    final icons = brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // iOS takes the brightness of the bar, Android that of its icons.
      statusBarBrightness: brightness,
      statusBarIconBrightness: icons,
      systemNavigationBarColor: colors.canvas,
      systemNavigationBarDividerColor: colors.canvas,
      systemNavigationBarIconBrightness: icons,
    );
  }

  static InputDecorationThemeData _inputTheme(AppColors colors, AppType type) {
    OutlineInputBorder border(Color color, [double width = _strokeWidth]) =>
        OutlineInputBorder(
          borderRadius: AppShape.controlRadius,
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceSunken,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.x4,
        vertical: AppSpace.x3,
      ),
      labelStyle: type.body.copyWith(color: colors.textSecondary),
      floatingLabelStyle: type.label,
      hintStyle: type.body.copyWith(color: colors.textTertiary),
      helperStyle: type.caption,
      counterStyle: type.caption.tabular,
      errorStyle: type.caption.copyWith(color: colors.signalText),
      prefixIconColor: colors.textSecondary,
      suffixIconColor: colors.textSecondary,
      border: border(colors.lineStrong),
      enabledBorder: border(colors.lineStrong),
      disabledBorder: border(colors.line),
      focusedBorder: border(colors.focus, _focusWidth),
      errorBorder: border(colors.signal),
      focusedErrorBorder: border(colors.signal, _focusWidth),
    );
  }

  /// Ink on paper: the primary action.
  static ButtonStyle _solidButton(AppColors colors, AppType type) =>
      _buttonBase(colors, type).copyWith(
        backgroundColor: _enabledOr(colors.textPrimary, colors.line),
        foregroundColor: _enabledOr(colors.canvas, colors.textTertiary),
        overlayColor: _overlay(colors.canvas),
      );

  static ButtonStyle _quietButton(AppColors colors, AppType type) =>
      _buttonBase(colors, type).copyWith(
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: _enabledOr(colors.textPrimary, colors.textTertiary),
        overlayColor: _overlay(colors.textPrimary),
      );

  static ButtonStyle _buttonBase(AppColors colors, AppType type) => ButtonStyle(
    elevation: const WidgetStatePropertyAll(0),
    minimumSize: const WidgetStatePropertyAll(Size.square(_minTarget)),
    textStyle: WidgetStatePropertyAll(type.bodyStrong),
    side: _focusableSide(colors),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: AppShape.controlRadius),
    ),
  );

  /// The resting outline, replaced under keyboard focus by a 2 dp ring drawn
  /// 2 dp outside the control (which is what a stroke alignment of 3 gives).
  static WidgetStateProperty<BorderSide?> _focusableSide(
    AppColors colors, {
    BorderSide? rest,
    BorderSide? disabled,
  }) => WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return disabled ?? rest;
    if (states.contains(WidgetState.focused)) {
      return BorderSide(
        color: colors.focus,
        width: _focusWidth,
        strokeAlign: 3,
      );
    }
    return rest;
  });

  static IconThemeData _navIcon(AppColors colors, {required bool selected}) =>
      IconThemeData(
        color: selected ? colors.textPrimary : colors.textSecondary,
        size: AppIconSizes.lg,
      );

  static TextStyle _navLabel(
    AppColors colors,
    AppType type, {
    required bool selected,
  }) => type.caption.copyWith(
    color: selected ? colors.textPrimary : colors.textSecondary,
    fontWeight: selected ? type.bodyStrong.fontWeight : null,
  );

  static Color _tint(AppColors colors, double alpha) =>
      colors.textPrimary.withValues(alpha: alpha);

  static WidgetStateProperty<Color?> _overlay(Color ink) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return ink.withValues(alpha: 0.12);
        }
        if (states.contains(WidgetState.hovered)) {
          return ink.withValues(alpha: 0.06);
        }
        return Colors.transparent;
      });

  static WidgetStateProperty<Color> _enabledOr(Color enabled, Color disabled) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? disabled : enabled,
      );

  static WidgetStateProperty<Color> _selectedOr(Color selected, Color rest) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? selected : rest,
      );
}
