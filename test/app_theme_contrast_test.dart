import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/services/theme_service.dart';
import 'package:money_checker/theme/app_colors.dart';
import 'package:money_checker/theme/app_theme.dart';

double _linearize(double channel) {
  return channel <= 0.03928
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color c) {
  final r = _linearize(c.r);
  final g = _linearize(c.g);
  final b = _linearize(c.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double contrastRatio(Color foreground, Color background) {
  final l1 = _relativeLuminance(foreground);
  final l2 = _relativeLuminance(background);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('WCAG AA contrast (>= 4.5:1) cho AppTheme Light & Dark', () {
    void verifyTheme(ThemeData theme, String modeName) {
      final scheme = theme.colorScheme;
      final colors = theme.extension<AppColors>()!;
      final surface = scheme.surface;
      final scaffoldBg = theme.scaffoldBackgroundColor;

      // Chữ chính và chữ phụ trên surface & scaffold
      expect(
        contrastRatio(scheme.onSurface, surface),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: onSurface trên surface',
      );
      expect(
        contrastRatio(scheme.onSurfaceVariant, surface),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: onSurfaceVariant trên surface',
      );
      expect(
        contrastRatio(scheme.onSurface, scaffoldBg),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: onSurface trên scaffoldBg',
      );

      // Chữ trên nút/AppBar vàng thương hiệu
      expect(
        contrastRatio(colors.onBrandYellow, colors.brandYellow),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: onBrandYellow trên brandYellow',
      );

      // Màu thu / chi / chuyển khoản / cảnh báo trên bề mặt thẻ
      expect(
        contrastRatio(colors.income, surface),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: income trên surface',
      );
      expect(
        contrastRatio(colors.expense, surface),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: expense trên surface',
      );
      expect(
        contrastRatio(colors.transfer, surface),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: transfer trên surface',
      );
      expect(
        contrastRatio(colors.warning, surface),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: warning trên surface',
      );

      // Notice banner
      expect(
        contrastRatio(colors.noticeBannerFg, colors.noticeBannerBg),
        greaterThanOrEqualTo(4.5),
        reason: '$modeName: noticeBannerFg trên noticeBannerBg',
      );
    }

    test('Light theme đạt WCAG AA', () {
      verifyTheme(AppTheme.light(), 'Light');
    });

    test('Dark theme đạt WCAG AA', () {
      verifyTheme(AppTheme.dark(), 'Dark');
    });
  });

  group('ThemeService persistence', () {
    late Directory tempDirectory;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp('theme-service-');
      Hive.init(tempDirectory.path);
      await Hive.openBox<dynamic>('app_settings');
    });

    tearDown(() async {
      await Hive.close();
      await tempDirectory.delete(recursive: true);
    });

    test('mặc định system, lưu và khôi phục light/dark', () async {
      expect(ThemeService.themeMode, ThemeMode.system);
      await ThemeService.setThemeMode(ThemeMode.dark);
      expect(ThemeService.themeMode, ThemeMode.dark);
      await ThemeService.setThemeMode(ThemeMode.light);
      expect(ThemeService.themeMode, ThemeMode.light);
    });
  });
}
