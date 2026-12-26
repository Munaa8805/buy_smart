import 'package:flutter/material.dart';

/// Colour tokens from `design/buysmart_design_system.md` (dark palette).
abstract final class AppColors {
  static const orange = Color(0xFFFF6B2B);
  static const onOrange = Color(0xFF261813);
  static const white = Color(0xFFFFFFFF);
  static const onWhite = Color(0xFF1D100C);
  static const success = Color(0xFF4ADE80);
  static const warning = Color(0xFFFBBF24);
  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF690005);

  static const surfaceLowest = Color(0xFF170B07);
  static const surface = Color(0xFF1D100C);
  static const surfaceContainer = Color(0xFF2A1C17);
  static const surfaceHigh = Color(0xFF352721);
  static const surfaceHighest = Color(0xFF41312C);
  static const onSurface = Color(0xFFF7DDD4);
  static const onSurfaceVariant = Color(0xFFE2BFB3);
  static const outline = Color(0xFFA98A7F);
  static const outlineVariant = Color(0xFF594138);
}

abstract final class Gap {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

abstract final class Radii {
  static const double base = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;
}

abstract final class Motion {
  static const stateChange = Duration(milliseconds: 120);
  static const surfaceEnter = Duration(milliseconds: 220);
  static const enterCurve = Cubic(0.2, 0, 0, 1);
}

/// Type tokens. Colour defaults to white; override with `copyWith`.
abstract final class AppText {
  static const _display = TextStyle(
    fontFamily: 'Alatsi',
    fontWeight: FontWeight.w400,
    color: AppColors.white,
  );

  static TextStyle _sans(double size, double line, int weight, double spacing) {
    return TextStyle(
      fontFamily: 'Instrument Sans',
      fontSize: size,
      height: line / size,
      letterSpacing: spacing,
      fontWeight: FontWeight.values[weight ~/ 100 - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      color: AppColors.white,
    );
  }

  static TextStyle _mono(double size, double line, int weight) {
    return TextStyle(
      fontFamily: 'Spline Sans Mono',
      fontSize: size,
      height: line / size,
      fontWeight: FontWeight.values[weight ~/ 100 - 1],
      fontVariations: [FontVariation('wght', weight.toDouble())],
      fontFeatures: const [FontFeature.tabularFigures()],
      color: AppColors.white,
    );
  }

  static final displayMobile = _display.copyWith(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.25,
  );
  static final headlineLg = _display.copyWith(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.2,
  );
  static final headlineMd = _display.copyWith(fontSize: 20, height: 26 / 20);

  static final titleLg = _sans(18, 24, 600, 0);
  static final titleMd = _sans(15, 20, 600, 0);
  static final bodyLg = _sans(16, 24, 400, 0);
  static final bodyMd = _sans(14, 20, 400, 0);
  static final bodySm = _sans(12, 16, 400, 0.1);
  static final labelLg = _sans(14, 20, 600, 0.1);
  static final labelMd = _sans(12, 16, 600, 0.2);
  static final labelSm = _sans(12, 14, 500, 0.2);

  static final monoSm = _mono(12, 16, 500);
  static final monoMd = _mono(15, 20, 600);
  static final monoLg = _mono(20, 26, 500);
}

extension TextStyleTint on TextStyle {
  TextStyle tint(Color color) => copyWith(color: color);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.orange,
    onPrimary: AppColors.onOrange,
    secondary: AppColors.white,
    onSecondary: AppColors.onWhite,
    error: AppColors.error,
    onError: AppColors.onError,
    surface: AppColors.surface,
    onSurface: AppColors.onSurface,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    outline: AppColors.outline,
    outlineVariant: AppColors.outlineVariant,
    surfaceContainerLowest: AppColors.surfaceLowest,
    surfaceContainer: AppColors.surfaceContainer,
    surfaceContainerHigh: AppColors.surfaceHigh,
    surfaceContainerHighest: AppColors.surfaceHighest,
  );

  OutlineInputBorder border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.surface,
    fontFamily: 'Instrument Sans',
    textTheme: TextTheme(
      displaySmall: AppText.displayMobile,
      headlineMedium: AppText.headlineLg,
      headlineSmall: AppText.headlineMd,
      titleLarge: AppText.titleLg,
      titleMedium: AppText.titleMd,
      bodyLarge: AppText.bodyLg,
      bodyMedium: AppText.bodyMd,
      bodySmall: AppText.bodySm,
      labelLarge: AppText.labelLg,
      labelMedium: AppText.labelMd,
      labelSmall: AppText.labelSm,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.orange,
      selectionHandleColor: AppColors.orange,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surfaceHigh,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      hintStyle: AppText.bodyMd.tint(AppColors.outline),
      errorStyle: AppText.bodySm.tint(AppColors.error),
      errorMaxLines: 2,
      prefixIconColor: AppColors.onSurfaceVariant,
      suffixIconColor: AppColors.onSurfaceVariant,
      enabledBorder: border(AppColors.outlineVariant),
      focusedBorder: border(AppColors.orange),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error, 1.5),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceHighest,
      contentTextStyle: AppText.bodyMd,
      actionTextColor: AppColors.orange,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surfaceContainer,
      showDragHandle: true,
      dragHandleColor: AppColors.outlineVariant,
    ),
  );
}
