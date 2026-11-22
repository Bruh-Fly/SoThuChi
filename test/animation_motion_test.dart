import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/screens/pin_lock_screen.dart';
import 'package:money_checker/services/budget_service.dart';
import 'package:money_checker/theme/app_theme.dart';
import 'package:money_checker/utils/motion_utils.dart';
import 'package:money_checker/widgets/budget_widgets.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('motion-test-');
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>('app_settings');
    await Hive.box<dynamic>('app_settings').put('pin_salt', 's1');
    await Hive.box<dynamic>('app_settings').put('pin_hash', 'expected-hash');
  });

  testWidgets('MotionUtils tôn trọng MediaQuery.disableAnimations', (
    tester,
  ) async {
    late Duration normalDuration;
    late Duration reducedDuration;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: false),
        child: Builder(
          builder: (ctx) {
            normalDuration = MotionUtils.of(ctx, MotionUtils.medium);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(normalDuration, MotionUtils.medium);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (ctx) {
            reducedDuration = MotionUtils.of(ctx, MotionUtils.medium);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(reducedDuration, Duration.zero);
  });

  testWidgets('E-10 & F-07: PIN sai rung an toàn và BudgetRing animate mượt', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const PinEntryScreen(title: 'Mở khóa'),
      ),
    );

    // Nhập 4 số sai -> hiện lỗi và chạy shake animation không lỗi
    for (final digit in ['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('PIN không chính xác'), findsOneWidget);

    // Kiểm tra BudgetRing với disableAnimations: true không lỗi
    const summary = BudgetSummary(1000000, 750000);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(body: Center(child: BudgetRing(summary: summary))),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
