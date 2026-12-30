import 'package:material_ui/material_ui.dart';

class AppColors {
  static const navy = Color(0xFF0B2D4B);
  static const navyDark = Color(0xFF06192B);
  static const teal = Color(0xFF006477);
  static const cyan = Color(0xFF13B5C4);
  static const pale = Color(0xFFF2F7FC);
  static const darkSurface = Color(0xFF102C44);
  static const white = Color(0xFFFFFFFF);
  static const text = Color(0xFF17324D);
  static const muted = Color(0xFF7A8B9B);
  static const error = Color(0xFFC43D4B);
  static const success = Color(0xFF20855B);
}

ThemeData buildAppTheme({Brightness brightness = Brightness.light}) {
  final isDark = brightness == Brightness.dark;
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: isDark ? AppColors.cyan : AppColors.teal,
      brightness: brightness,
      primary: isDark ? AppColors.cyan : AppColors.teal,
      surface: isDark ? AppColors.darkSurface : AppColors.white,
    ),
  );

  return base.copyWith(
    scaffoldBackgroundColor: isDark ? AppColors.navyDark : AppColors.pale,
    textTheme: base.textTheme.apply(
      bodyColor: isDark ? AppColors.white : AppColors.text,
      displayColor: isDark ? AppColors.white : AppColors.text,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? AppColors.navyDark : AppColors.pale,
      foregroundColor: isDark ? AppColors.white : AppColors.navy,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: isDark ? AppColors.darkSurface : AppColors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF29475F) : const Color(0xFFE2EAF1),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.cyan, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
}
