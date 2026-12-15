<<<<<<< HEAD
import 'package:material_ui/material_ui.dart';
=======
import 'package:flutter/material.dart';
import 'services/app_settings.dart';
export 'services/app_settings.dart' show AppPalette, AppSettings, AppSettingsScope;
>>>>>>> front-end_calvin

class AppTheme {
  static AppPalette get palette => AppSettings.instance.palette;
  static AppPalette of(BuildContext context) => AppSettings.of(context).palette;
  static Color get muted => palette.muted;
  static Color get fieldColor => palette.inset;

  /// Gaya serif (Newsreader) untuk judul dan link bergaya editorial.
  static TextStyle serif({double size = 32, Color? color}) => TextStyle(
        fontFamily: 'Newsreader',
        fontSize: size,
        fontWeight: FontWeight.w400,
        color: color ?? palette.ink,
      );

  static ThemeData get light => themeData(AppPalette.paper);
  static ThemeData get current => themeData(palette);

  static ThemeData themeData(AppPalette p) {
    final baseScheme = p.isDark
        ? ColorScheme.dark(
            primary: p.surfaceStrong,
            onPrimary: p.onPrimary,
            secondary: p.accent,
            onSecondary: p.onPrimary,
            surface: p.card,
            onSurface: p.ink,
            error: p.danger,
          )
        : ColorScheme.light(
            primary: p.surfaceStrong,
            onPrimary: p.onPrimary,
            secondary: p.accent,
            onSecondary: p.onPrimary,
            surface: p.card,
            onSurface: p.ink,
            error: p.danger,
          );

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: p.bg,
      cardColor: p.card,
      dividerColor: p.divider,
      colorScheme: baseScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.isDark ? p.inset : p.ink,
        contentTextStyle: TextStyle(color: p.isDark ? p.ink : p.onPrimary),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: p.body),
        bodyMedium: TextStyle(color: p.body),
        bodySmall: TextStyle(color: p.muted),
        titleLarge: TextStyle(color: p.ink),
        titleMedium: TextStyle(color: p.ink),
        titleSmall: TextStyle(color: p.ink),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.surfaceStrong,
          foregroundColor: p.onPrimary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.inset,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
