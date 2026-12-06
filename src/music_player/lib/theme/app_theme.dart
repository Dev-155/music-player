import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF101012);
  static const Color surface = Color(0xFF19191D);
  static const Color surfaceElevated = Color(0xFF22222A);
  static const Color surfaceWarm = Color(0xFF241C1A);
  static const Color accent = Color(0xFFFF7A59);
  static const Color accentLight = Color(0x33FF7A59);
  static const Color secondaryAccent = Color(0xFF63D6C8);
  static const Color warning = Color(0xFFF4C95D);
  static const Color textPrimary = Color(0xFFF7F4EE);
  static const Color textSecondary = Color(0xFFC9C1B8);
  static const Color textMuted = Color(0xFF807A72);
  static const Color border = Color(0xFF343138);
  static const Color trackFilled = accent;
  static const Color trackEmpty = Color(0xFF3B383F);
  static const Color danger = Color(0xFFFF5C72);
  static const Color shadow = Color(0x59000000);

  static ThemeData get lightTheme {
    final roundedRectangle = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: secondaryAccent,
        tertiary: warning,
        surface: surface,
        error: danger,
        onPrimary: Color(0xFF1A1110),
        onSurface: textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: accentLight,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color:
                states.contains(WidgetState.selected) ? accent : textSecondary,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color:
                states.contains(WidgetState.selected) ? accent : textSecondary,
          ),
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: trackFilled,
        inactiveTrackColor: trackEmpty,
        thumbColor: accent,
        overlayColor: accentLight,
        trackHeight: 3.0,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: const Color(0xFF1A1110),
          disabledBackgroundColor: trackEmpty,
          disabledForegroundColor: textMuted,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: roundedRectangle,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: border, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: roundedRectangle,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: secondaryAccent,
          shape: roundedRectangle,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textSecondary,
          disabledForegroundColor: textMuted,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceElevated,
        contentTextStyle: const TextStyle(color: textPrimary),
        actionTextColor: secondaryAccent,
        behavior: SnackBarBehavior.floating,
        shape: roundedRectangle,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: const TextStyle(color: textSecondary),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: border),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: accent),
          borderRadius: BorderRadius.circular(8),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: danger),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: danger),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
