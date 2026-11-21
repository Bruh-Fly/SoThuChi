import 'package:flutter/material.dart';

/// ThemeExtension cung cấp các màu ngữ nghĩa tài chính và bề mặt chuyên biệt
/// đạt chuẩn tương phản WCAG AA (>= 4.5:1) cho cả chế độ Sáng và Tối.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color brandYellow;
  final Color onBrandYellow;
  final Color income;
  final Color expense;
  final Color transfer;
  final Color warning;
  final Color noticeBannerBg;
  final Color noticeBannerFg;
  final Color keypadSurface;
  final Color keypadKeyBg;
  final Color subtleBorder;

  const AppColors({
    required this.brandYellow,
    required this.onBrandYellow,
    required this.income,
    required this.expense,
    required this.transfer,
    required this.warning,
    required this.noticeBannerBg,
    required this.noticeBannerFg,
    required this.keypadSurface,
    required this.keypadKeyBg,
    required this.subtleBorder,
  });

  static const AppColors light = AppColors(
    brandYellow: Color(0xFFFFD740),
    onBrandYellow: Color(0xFF1F1F1F),
    income: Color(0xFF2E7D32), // contrast ~5.14:1 trên trắng
    expense: Color(0xFFC62828), // contrast ~5.62:1 trên trắng
    transfer: Color(0xFF455A64), // contrast ~7.35:1 trên trắng
    warning: Color(0xFFBF360C), // contrast ~5.72:1 trên trắng
    noticeBannerBg: Color(0xFFFFF8E1),
    noticeBannerFg: Color(0xFF4E342E),
    keypadSurface: Color(0xFFE0E0E0),
    keypadKeyBg: Color(0xFFFFFFFF),
    subtleBorder: Color(0xFFE0E0E0),
  );

  static const AppColors dark = AppColors(
    brandYellow: Color(0xFFFFD740),
    onBrandYellow: Color(0xFF1F1F1F),
    income: Color(0xFF66BB6A), // contrast ~7.6:1 trên #1E1E1E
    expense: Color(0xFFFF6E6E), // contrast ~6.4:1 trên #1E1E1E
    transfer: Color(0xFF90A4AE), // contrast ~6.7:1 trên #1E1E1E
    warning: Color(0xFFFFB74D), // contrast ~9.6:1 trên #1E1E1E
    noticeBannerBg: Color(0xFF2C2612),
    noticeBannerFg: Color(0xFFFFE082),
    keypadSurface: Color(0xFF1A1A1A),
    keypadKeyBg: Color(0xFF2C2C2C),
    subtleBorder: Color(0xFF333333),
  );

  @override
  AppColors copyWith({
    Color? brandYellow,
    Color? onBrandYellow,
    Color? income,
    Color? expense,
    Color? transfer,
    Color? warning,
    Color? noticeBannerBg,
    Color? noticeBannerFg,
    Color? keypadSurface,
    Color? keypadKeyBg,
    Color? subtleBorder,
  }) => AppColors(
    brandYellow: brandYellow ?? this.brandYellow,
    onBrandYellow: onBrandYellow ?? this.onBrandYellow,
    income: income ?? this.income,
    expense: expense ?? this.expense,
    transfer: transfer ?? this.transfer,
    warning: warning ?? this.warning,
    noticeBannerBg: noticeBannerBg ?? this.noticeBannerBg,
    noticeBannerFg: noticeBannerFg ?? this.noticeBannerFg,
    keypadSurface: keypadSurface ?? this.keypadSurface,
    keypadKeyBg: keypadKeyBg ?? this.keypadKeyBg,
    subtleBorder: subtleBorder ?? this.subtleBorder,
  );

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      brandYellow: Color.lerp(brandYellow, other.brandYellow, t)!,
      onBrandYellow: Color.lerp(onBrandYellow, other.onBrandYellow, t)!,
      income: Color.lerp(income, other.income, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      transfer: Color.lerp(transfer, other.transfer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      noticeBannerBg: Color.lerp(noticeBannerBg, other.noticeBannerBg, t)!,
      noticeBannerFg: Color.lerp(noticeBannerFg, other.noticeBannerFg, t)!,
      keypadSurface: Color.lerp(keypadSurface, other.keypadSurface, t)!,
      keypadKeyBg: Color.lerp(keypadKeyBg, other.keypadKeyBg, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
