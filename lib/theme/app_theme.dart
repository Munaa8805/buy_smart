import 'package:flutter/material.dart';

/// Colour tokens from `design/buysmart_design_system.md` (dark palette).
abstract final class AppColors {
  /// Main buttons, prices and selected items.
  static const orange = Color(0xFFFF6B2B);

  /// Text and icons on [orange].
  static const onOrange = Color(0xFF261813);

  /// Titles and the second button style.
  static const white = Color(0xFFFFFFFF);

  /// Text and icons on [white].
  static const onWhite = Color(0xFF1D100C);

  /// In stock, delivered and confirmed.
  static const success = Color(0xFF4ADE80);

  /// Low stock.
  static const warning = Color(0xFFFBBF24);

  /// Error messages and Sign Out.
  static const error = Color(0xFFFFB4AB);

  /// Text and icons on [error].
  static const onError = Color(0xFF690005);

  /// Bottom navigation; the darkest colour.
  static const surfaceLowest = Color(0xFF170B07);

  /// Page background.
  static const surface = Color(0xFF1D100C);

  /// Cards.
  static const surfaceContainer = Color(0xFF2A1C17);

  /// Input fields and chips.
  static const surfaceHigh = Color(0xFF352721);

  /// Disabled buttons and pop-up messages.
  static const surfaceHighest = Color(0xFF41312C);

  /// Normal text.
  static const onSurface = Color(0xFFF7DDD4);

  /// Softer, less important text.
  static const onSurfaceVariant = Color(0xFFE2BFB3);

  /// Hint text.
  static const outline = Color(0xFFA98A7F);

  /// Thin borders and dividers.
  static const outlineVariant = Color(0xFF594138);
}

/// Spacing between and inside widgets, in pixels.
abstract final class Gap {
  /// Extra small.
  static const double xs = 4;

  /// Small.
  static const double sm = 8;

  /// Medium.
  static const double md = 12;

  /// Large; the normal page margin.
  static const double lg = 16;

  /// Extra large; between sections.
  static const double xl = 24;
}

/// Corner roundness, in pixels.
abstract final class Radii {
  /// Smallest corners, such as the logo.
  static const double base = 10;

  /// Input fields and small photos.
  static const double md = 12;

  /// Small cards.
  static const double lg = 16;

  /// Large cards.
  static const double xl = 24;

  /// Fully rounded, like a pill.
  static const double full = 999;
}

/// Animation timing.
abstract final class Motion {
  /// Small changes, such as a switch moving.
  static const stateChange = Duration(milliseconds: 120);

  /// Larger changes, such as a new photo.
  static const surfaceEnter = Duration(milliseconds: 220);

  /// Starts fast and ends softly.
  static const enterCurve = Cubic(0.2, 0, 0, 1);
}

/// Type tokens. Colour defaults to white; override with `copyWith`.
abstract final class AppText {
  /// Base style for headings.
  static const _display = TextStyle(
    fontFamily: 'Alatsi',
    fontWeight: FontWeight.w400,
    color: AppColors.white,
  );

  /// Builds a normal text style. [line] is the line height in pixels.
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

  /// Builds a number style in which every digit has the same width.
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

  /// The largest heading, on the welcome page.
  static final displayMobile = _display.copyWith(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.25,
  );

  /// Page headings.
  static final headlineLg = _display.copyWith(
    fontSize: 24,
    height: 30 / 24,
    letterSpacing: -0.2,
  );

  /// Header titles and card headings.
  static final headlineMd = _display.copyWith(fontSize: 20, height: 26 / 20);

  /// Section titles.
  static final titleLg = _sans(18, 24, 600, 0);

  /// Item titles.
  static final titleMd = _sans(15, 20, 600, 0);

  /// Large paragraph text.
  static final bodyLg = _sans(16, 24, 400, 0);

  /// Normal paragraph text.
  static final bodyMd = _sans(14, 20, 400, 0);

  /// Small notes.
  static final bodySm = _sans(12, 16, 400, 0.1);

  /// Large button text.
  static final labelLg = _sans(14, 20, 600, 0.1);

  /// Links, chips and small button text.
  static final labelMd = _sans(12, 16, 600, 0.2);

  /// The smallest labels.
  static final labelSm = _sans(12, 14, 500, 0.2);

  /// Small numbers, such as stock and IDs.
  static final monoSm = _mono(12, 16, 500);

  /// Prices in lists.
  static final monoMd = _mono(15, 20, 600);

  /// Large prices and totals.
  static final monoLg = _mono(20, 26, 500);
}

/// Adds a shortcut for recolouring a text style.
extension TextStyleTint on TextStyle {
  /// Returns the same style in another [color].
  TextStyle tint(Color color) => copyWith(color: color);
}

/// Builds the Flutter theme from the tokens above.
ThemeData buildAppTheme() {
  // Our colours mapped to Flutter's colour roles.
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
