import 'package:flutter/material.dart';

/// Deep charcoal, warm ivory, muted stone and restrained antique gold.
abstract final class EchoColors {
  static const Color ink = Color(0xFF14161A);
  static const Color charcoal = Color(0xFF1C1F24);
  static const Color charcoalSoft = Color(0xFF262A31);
  static const Color charcoalLine = Color(0xFF343A43);
  static const Color ivory = Color(0xFFF4EEE2);
  static const Color ivoryRaised = Color(0xFFFBF8F2);
  static const Color paper = Color(0xFFEAE1D1);
  static const Color stone = Color(0xFFB8AE9C);
  static const Color stoneDeep = Color(0xFF6B6458);
  static const Color stoneOnDark = Color(0xFFA7A092);
  static const Color gold = Color(0xFFB48A3C);
  static const Color goldBright = Color(0xFFD9B466);
  static const Color goldSoft = Color(0xFFEAD7AE);
  static const Color goldDeep = Color(0xFF7C5C24);
  static const Color line = Color(0xFFDDD2BE);
  static const Color lineSoft = Color(0xFFE9E0D0);
  static const Color rust = Color(0xFF9C4A36);
  static const Color rustSoft = Color(0xFFF1DDD6);
  static const Color sage = Color(0xFF4F6B52);
  static const Color sageSoft = Color(0xFFDDE6D8);
}

abstract final class EchoFonts {
  static const String serif = 'CormorantGaramond';
  static const String sans = 'Outfit';
}

abstract final class EchoTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: EchoColors.charcoal,
      onPrimary: EchoColors.ivory,
      primaryContainer: EchoColors.paper,
      onPrimaryContainer: EchoColors.ink,
      secondary: EchoColors.gold,
      onSecondary: EchoColors.ink,
      secondaryContainer: EchoColors.goldSoft,
      onSecondaryContainer: EchoColors.ink,
      tertiary: EchoColors.sage,
      onTertiary: EchoColors.ivory,
      error: EchoColors.rust,
      onError: EchoColors.ivory,
      errorContainer: EchoColors.rustSoft,
      onErrorContainer: EchoColors.rust,
      surface: EchoColors.ivory,
      onSurface: EchoColors.ink,
      surfaceContainerLowest: EchoColors.ivoryRaised,
      surfaceContainerLow: EchoColors.ivoryRaised,
      surfaceContainer: EchoColors.ivoryRaised,
      surfaceContainerHigh: EchoColors.paper,
      surfaceContainerHighest: EchoColors.paper,
      onSurfaceVariant: EchoColors.stoneDeep,
      outline: EchoColors.line,
      outlineVariant: EchoColors.lineSoft,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: EchoColors.charcoal,
      onInverseSurface: EchoColors.ivory,
      inversePrimary: EchoColors.goldBright,
    );

    final text = TextTheme(
      displayLarge: serif(62, FontWeight.w500, height: 0.96),
      displayMedium: serif(48, FontWeight.w500, height: 1.0),
      displaySmall: serif(38, FontWeight.w500, height: 1.04),
      headlineLarge: serif(34, FontWeight.w500, height: 1.06),
      headlineMedium: serif(28, FontWeight.w500, height: 1.1),
      headlineSmall: serif(24, FontWeight.w500, height: 1.14),
      titleLarge: serif(22, FontWeight.w600, height: 1.18),
      titleMedium: sans(16, FontWeight.w500, height: 1.35),
      titleSmall: sans(14, FontWeight.w500, height: 1.35),
      bodyLarge: sans(16, FontWeight.w400, height: 1.62),
      bodyMedium: sans(14.5, FontWeight.w400, height: 1.58),
      bodySmall: sans(12.5, FontWeight.w400, height: 1.5),
      labelLarge: sans(13, FontWeight.w500, height: 1.2, letterSpacing: 0.6),
      labelMedium: sans(12, FontWeight.w500, height: 1.2, letterSpacing: 1.1),
      labelSmall: sans(11, FontWeight.w600, height: 1.2, letterSpacing: 1.7),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: EchoColors.ivory,
      textTheme: text,
      fontFamily: EchoFonts.sans,
      dividerColor: EchoColors.line,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: EchoColors.ivory,
        foregroundColor: EchoColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(color: EchoColors.ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: EchoColors.ivoryRaised,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        labelStyle: text.bodyMedium?.copyWith(color: EchoColors.stoneDeep),
        hintStyle: text.bodyMedium?.copyWith(color: EchoColors.stone),
        helperStyle: text.bodySmall?.copyWith(color: EchoColors.stoneDeep),
        errorStyle: text.bodySmall?.copyWith(color: EchoColors.rust),
        errorMaxLines: 3,
        border: _border(EchoColors.line),
        enabledBorder: _border(EchoColors.line),
        focusedBorder: _border(EchoColors.gold, width: 1.6),
        errorBorder: _border(EchoColors.rust),
        focusedErrorBorder: _border(EchoColors.rust, width: 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: EchoColors.charcoal,
          foregroundColor: EchoColors.ivory,
          disabledBackgroundColor: EchoColors.paper,
          disabledForegroundColor: EchoColors.stoneDeep,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: EchoColors.ink,
          side: const BorderSide(color: EchoColors.line),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: EchoColors.goldDeep,
          textStyle: text.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: EchoColors.ivoryRaised,
        selectedColor: EchoColors.goldSoft,
        disabledColor: EchoColors.paper,
        side: const BorderSide(color: EchoColors.line),
        shape: const StadiumBorder(),
        labelStyle: text.bodySmall?.copyWith(color: EchoColors.ink),
        secondaryLabelStyle: text.bodySmall?.copyWith(color: EchoColors.ink),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: EchoColors.charcoal,
        contentTextStyle: text.bodyMedium?.copyWith(color: EchoColors.ivory),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: EchoColors.ivoryRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: EchoColors.ivory,
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: EchoColors.gold,
      ),
      cardTheme: CardThemeData(
        color: EchoColors.ivoryRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: EchoColors.line),
        ),
      ),
    );
  }

  static TextStyle serif(
    double size,
    FontWeight weight, {
    double height = 1.1,
    double letterSpacing = 0,
    Color color = EchoColors.ink,
    bool italic = false,
  }) {
    return TextStyle(
      fontFamily: EchoFonts.serif,
      fontFamilyFallback: const ['Georgia', 'Times New Roman', 'serif'],
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
    );
  }

  static TextStyle sans(
    double size,
    FontWeight weight, {
    double height = 1.5,
    double letterSpacing = 0,
    Color color = EchoColors.ink,
  }) {
    return TextStyle(
      fontFamily: EchoFonts.sans,
      fontFamilyFallback: const ['Segoe UI', 'Helvetica Neue', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
    );
  }

  static TextStyle overline({Color color = EchoColors.goldDeep}) =>
      sans(11, FontWeight.w600, height: 1.2, letterSpacing: 2.0, color: color);

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
