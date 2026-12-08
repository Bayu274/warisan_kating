import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:warisan_kating/shared/widgets/sketchbook_widgets.dart';

/// Global Hand-drawn Sketchbook design system for Warisan Kating.
class AppTheme {
  AppTheme._();

  static const Color primary = SketchPalette.sage;
  static const Color primaryDark = Color(0xFF556149);
  static const Color primaryLight = SketchPalette.sageLight;
  static const Color secondary = SketchPalette.terracotta;
  static const Color scaffoldBg = SketchPalette.paper;
  static const Color surfaceColor = SketchPalette.paperLight;
  static const Color textPrimary = SketchPalette.ink;
  static const Color textSecondary = SketchPalette.inkSoft;
  static const Color dividerColor = Color(0xFFCDBFA6);
  static const Color error = Color(0xFFB65E50);
  static const Color success = Color(0xFF667A59);

  static final BorderRadius borderRadius12 = BorderRadius.circular(11);

  static final ColorScheme _colorScheme = ColorScheme.fromSeed(
    seedColor: primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: primary,
    onPrimary: surfaceColor,
    primaryContainer: primaryLight,
    onPrimaryContainer: primaryDark,
    secondary: secondary,
    onSecondary: surfaceColor,
    tertiary: SketchPalette.mustard,
    surface: surfaceColor,
    onSurface: textPrimary,
    surfaceContainerHighest: SketchPalette.paperShade,
    outline: SketchPalette.line,
    outlineVariant: dividerColor,
    error: error,
    onError: Colors.white,
  );

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      brightness: Brightness.light,
    );

    final handText = GoogleFonts.patrickHandTextTheme(base.textTheme);
    final textTheme = handText.copyWith(
      displayLarge: GoogleFonts.caveat(
        fontSize: 44,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      displayMedium: GoogleFonts.caveat(
        fontSize: 38,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      displaySmall: GoogleFonts.caveat(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      headlineLarge: GoogleFonts.caveat(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      headlineMedium: GoogleFonts.caveat(
        fontSize: 29,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      headlineSmall: GoogleFonts.caveat(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      titleLarge: GoogleFonts.patrickHand(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      titleMedium: GoogleFonts.patrickHand(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      titleSmall: GoogleFonts.patrickHand(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      bodyLarge: GoogleFonts.patrickHand(
        fontSize: 17,
        color: textPrimary,
      ),
      bodyMedium: GoogleFonts.patrickHand(
        fontSize: 15,
        color: textPrimary,
      ),
      bodySmall: GoogleFonts.patrickHand(
        fontSize: 13,
        color: textSecondary,
      ),
      labelLarge: GoogleFonts.patrickHand(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      labelMedium: GoogleFonts.patrickHand(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      labelSmall: GoogleFonts.patrickHand(
        fontSize: 12,
        color: textSecondary,
      ),
    );

    const inkSide = BorderSide(color: SketchPalette.ink, width: 1.6);
    const buttonShape = SketchOutlineBorder(
      side: inkSide,
      radius: 10,
      shadow: true,
      hatch: false,
    );

    return base.copyWith(
      textTheme: textTheme,
      primaryColor: primary,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: surfaceColor,
      splashColor: primary.withValues(alpha: 0.10),
      highlightColor: primary.withValues(alpha: 0.06),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
        shape: const SketchBottomLineBorder(),
        titleTextStyle: GoogleFonts.patrickHand(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        iconTheme: const IconThemeData(color: textPrimary, size: 24),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        color: surfaceColor,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: SketchOutlineBorder(
          side: BorderSide(color: SketchPalette.ink, width: 1.5),
          radius: 10,
          shadow: true,
          hatch: true,
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: surfaceColor,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: buttonShape,
          textStyle: GoogleFonts.patrickHand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: surfaceColor,
          disabledBackgroundColor: SketchPalette.paperShade,
          disabledForegroundColor: textSecondary,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: buttonShape,
          textStyle: GoogleFonts.patrickHand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          backgroundColor: SketchPalette.paperLight,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: inkSide,
          shape: buttonShape,
          textStyle: GoogleFonts.patrickHand(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryDark,
          textStyle: GoogleFonts.patrickHand(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFFFDF7),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: const SketchInputBorder(
          borderSide: BorderSide(color: SketchPalette.ink, width: 1.4),
        ),
        enabledBorder: const SketchInputBorder(
          borderSide: BorderSide(color: SketchPalette.ink, width: 1.4),
        ),
        focusedBorder: const SketchInputBorder(
          borderSide: BorderSide(color: primary, width: 2.2),
        ),
        errorBorder: const SketchInputBorder(
          borderSide: BorderSide(color: error, width: 1.6),
        ),
        focusedErrorBorder: const SketchInputBorder(
          borderSide: BorderSide(color: error, width: 2.2),
        ),
        disabledBorder: SketchInputBorder(
          borderSide: BorderSide(
            color: SketchPalette.line.withValues(alpha: 0.6),
            width: 1.2,
          ),
        ),
        labelStyle: GoogleFonts.patrickHand(color: textSecondary, fontSize: 17),
        hintStyle: GoogleFonts.patrickHand(
          color: textSecondary.withValues(alpha: 0.7),
          fontSize: 16,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SketchPalette.paperLight,
        selectedColor: primary,
        secondarySelectedColor: primaryLight,
        disabledColor: SketchPalette.paperShade,
        labelStyle: GoogleFonts.patrickHand(
          color: textPrimary,
          fontSize: 16,
        ),
        secondaryLabelStyle: GoogleFonts.patrickHand(
          color: primaryDark,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        side: const BorderSide(color: SketchPalette.ink, width: 1.3),
        shape: const SketchOutlineBorder(
          side: BorderSide(color: SketchPalette.ink, width: 1.3),
          radius: 9,
          shadow: true,
          hatch: false,
        ),
        showCheckmark: false,
      ),
      tabBarTheme: TabBarThemeData(
        indicator: const SketchTabIndicator(),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: textPrimary,
        unselectedLabelColor: textSecondary,
        labelStyle: GoogleFonts.patrickHand(
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.patrickHand(fontSize: 18),
        overlayColor: WidgetStatePropertyAll(primary.withValues(alpha: 0.08)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        backgroundColor: surfaceColor,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surfaceColor,
        modalBackgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: SketchOutlineBorder(
          side: BorderSide(color: SketchPalette.ink, width: 1.6),
          radius: 18,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const SketchOutlineBorder(
          side: BorderSide(color: SketchPalette.ink, width: 1.7),
          radius: 14,
          shadow: true,
          hatch: true,
        ),
        titleTextStyle: GoogleFonts.patrickHand(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),
      listTileTheme: const ListTileThemeData(iconColor: SketchPalette.ink),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: SketchPalette.paperShade,
      ),
      dividerTheme: const DividerThemeData(
        color: SketchPalette.line,
        thickness: 1.0,
        space: 20,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: SketchPalette.stickyYellow,
        contentTextStyle: GoogleFonts.patrickHand(
          color: textPrimary,
          fontSize: 17,
        ),
        actionTextColor: primaryDark,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const SketchOutlineBorder(
          side: BorderSide(color: SketchPalette.ink, width: 1.5),
          radius: 8,
          shadow: true,
          hatch: false,
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primaryLight,
        selectionHandleColor: primary,
      ),
    );
  }
}
