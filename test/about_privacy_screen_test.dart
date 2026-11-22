import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_checker/screens/about_privacy_screen.dart';
import 'package:money_checker/theme/app_theme.dart';

void main() {
  testWidgets('AboutPrivacyScreen hiển thị thông tin ứng dụng và chính sách quyền riêng tư ở Light & Dark', (
    tester,
  ) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(theme: theme, home: const AboutPrivacyScreen()),
      );
      expect(find.text('Giới thiệu & Quyền riêng tư'), findsOneWidget);
      expect(find.text('Chính sách quyền riêng tư'), findsOneWidget);
      expect(find.textContaining('Phiên bản'), findsOneWidget);
    }
  });
}
