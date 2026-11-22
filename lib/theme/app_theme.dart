import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Design System tập trung (Light + Dark) cho Sổ thu chi.
/// Dùng font hệ thống mặc định (Roboto/SF Pro); có thể đổi toàn bộ font bằng 1 dòng [fontFamily].
class AppTheme {
  AppTheme._();

  static const String? fontFamily = null;

  static ThemeData light() {
    const appColors = AppColors.light;
    const scheme = ColorScheme.light(
      primary: Color(0xFFFFD740),
      onPrimary: Color(0xFF1F1F1F),
      primaryContainer: Color(0xFFFFF1B8),
      onPrimaryContainer: Color(0xFF1F1F1F),
      secondary: Color(0xFF455A64),
      onSecondary: Color(0xFFFFFFFF),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF1F1F1F),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF5F5F5),
      surfaceContainer: Color(0xFFEEEEEE),
      surfaceContainerHigh: Color(0xFFE5E5E5),
      onSurfaceVariant: Color(0xFF5F5F5F),
      outline: Color(0xFFBDBDBD),
      outlineVariant: Color(0xFFE0E0E0),
      error: Color(0xFFC62828),
      onError: Color(0xFFFFFFFF),
    );
    return _buildTheme(
      scheme: scheme,
      appColors: appColors,
      scaffoldBg: const Color(0xFFF5F5F5),
      appBarBg: appColors.brandYellow,
      appBarFg: appColors.onBrandYellow,
    );
  }

  static ThemeData dark() {
    const appColors = AppColors.dark;
    const scheme = ColorScheme.dark(
      primary: Color(0xFFFFD740),
      onPrimary: Color(0xFF1F1F1F),
      primaryContainer: Color(0xFF4A3D0E),
      onPrimaryContainer: Color(0xFFFFE57F),
      secondary: Color(0xFF90A4AE),
      onSecondary: Color(0xFF121212),
      surface: Color(0xFF1E1E1E),
      onSurface: Color(0xFFF2F2F2),
      surfaceContainerLowest: Color(0xFF121212),
      surfaceContainerLow: Color(0xFF1A1A1A),
      surfaceContainer: Color(0xFF242424),
      surfaceContainerHigh: Color(0xFF2E2E2E),
      onSurfaceVariant: Color(0xFFBDBDBD),
      outline: Color(0xFF616161),
      outlineVariant: Color(0xFF333333),
      error: Color(0xFFFF6E6E),
      onError: Color(0xFF121212),
    );
    return _buildTheme(
      scheme: scheme,
      appColors: appColors,
      scaffoldBg: const Color(0xFF121212),
      appBarBg: const Color(0xFF1E1E1E),
      appBarFg: const Color(0xFFF2F2F2),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required AppColors appColors,
    required Color scaffoldBg,
    required Color appBarBg,
    required Color appBarFg,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final textTheme = _buildTextTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[appColors],
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: appBarFg),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: appBarFg,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: appColors.brandYellow,
        foregroundColor: appColors.onBrandYellow,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark
            ? scheme.primaryContainer
            : appColors.brandYellow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isDark ? scheme.onPrimaryContainer : appColors.onBrandYellow)
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: appColors.brandYellow,
          foregroundColor: appColors.onBrandYellow,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(48, 48),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? appColors.brandYellow
              : null,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? appColors.onBrandYellow
              : null,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal,
          ),
          TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.horizontal,
          ),
        },
      ),
    );
  }

  static TextTheme _buildTextTheme(ColorScheme scheme) {
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: scheme.onSurface),
      bodyMedium: TextStyle(fontSize: 14, color: scheme.onSurface),
      bodySmall: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
      labelLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
      labelSmall: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
    );
  }
}
