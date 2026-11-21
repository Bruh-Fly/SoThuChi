import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/chart_analytics_service.dart';
import 'package:money_checker/services/currency_service.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('chart-analytics-');
    Hive.init(tempDirectory.path);
    await Hive.openBox<dynamic>('app_settings');
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('filter bỏ qua chuyển khoản và lọc đúng khoảng ngày', () {
    final items = [
      Expense(
        title: 'Đồ ăn',
        amount: 50000,
        category: 'Đồ ăn',
        date: DateTime(2026, 4, 10),
        isIncome: false,
      ),
      Expense(
        title: 'Chuyển khoản',
        amount: 100000,
        category: 'Chuyển khoản',
        date: DateTime(2026, 4, 11),
        isIncome: false,
        transactionType: 'transfer',
      ),
      Expense(
        title: 'Lương',
        amount: 5000000,
        category: 'Lương',
        date: DateTime(2026, 4, 12),
        isIncome: true,
      ),
    ];

    final filtered = ChartAnalyticsService.filter(
      items,
      isIncome: false,
      mode: ChartMode.range,
      selected: DateTime(2026, 4, 1),
      range: DateTimeRange(
        start: DateTime(2026, 4, 1),
        end: DateTime(2026, 4, 30),
      ),
    );
    expect(filtered.length, 1);
    expect(filtered.single.title, 'Đồ ăn');
  });

  test('groupByCategory quy đổi ngoại tệ và legendEntries gộp phần dư thành Khác', () async {
    await CurrencyService.setPrimaryCurrency('VND');
    await CurrencyService.setCustomRateToPrimary('USD', 25000);

    final items = [
      for (var i = 1; i <= 6; i++)
        Expense(
          title: 'Cat $i',
          amount: i * 10000.0,
          category: 'Cat $i',
          date: DateTime(2026, 4, i),
          isIncome: false,
          accountCurrencyCode: 'VND',
        ),
      Expense(
        title: 'Cat 6',
        amount: 2,
        category: 'Cat 6',
        date: DateTime(2026, 4, 7),
        isIncome: false,
        accountCurrencyCode: 'USD',
      ),
    ];

    final sorted = ChartAnalyticsService.groupByCategory(items);
    expect(sorted.first.key, 'Cat 6');
    expect(sorted.first.value, 110000); // 60.000 + 2 * 25.000

    final legend = ChartAnalyticsService.legendEntries(sorted);
    expect(legend.length, ChartAnalyticsService.maxLegend);
    expect(legend.last.key, 'Khác');
    expect(legend.last.value, 30000); // Cat 2 (20k) + Cat 1 (10k)
  });
}
