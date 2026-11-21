import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../utils/category_style.dart';
import 'budget_service.dart';
import 'currency_service.dart';

enum ChartMode { week, month, year, range }

/// Logic tính kỳ thời gian, lọc giao dịch và gom nhóm dữ liệu cho màn Biểu đồ.
class ChartAnalyticsService {
  ChartAnalyticsService._();

  static const int maxLegend = 5;
  static const int maxPeriods = 60;

  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime startOf(ChartMode m, DateTime d) {
    switch (m) {
      case ChartMode.week:
        return DateTime(d.year, d.month, d.day - (d.weekday - 1));
      case ChartMode.year:
        return DateTime(d.year);
      case ChartMode.month:
      case ChartMode.range:
        return DateTime(d.year, d.month);
    }
  }

  static DateTime endOf(ChartMode m, DateTime s) {
    switch (m) {
      case ChartMode.week:
        return DateTime(s.year, s.month, s.day + 6);
      case ChartMode.year:
        return DateTime(s.year, 12, 31);
      case ChartMode.month:
      case ChartMode.range:
        return DateTime(s.year, s.month + 1, 0);
    }
  }

  static DateTime shift(ChartMode m, DateTime s, int step) {
    switch (m) {
      case ChartMode.week:
        return DateTime(s.year, s.month, s.day + 7 * step);
      case ChartMode.year:
        return DateTime(s.year + step);
      case ChartMode.month:
      case ChartMode.range:
        return DateTime(s.year, s.month + step);
    }
  }

  static int isoWeek(DateTime d) {
    final date = DateTime.utc(d.year, d.month, d.day);
    final thursday = date.add(Duration(days: 4 - date.weekday));
    final jan1 = DateTime.utc(thursday.year, 1, 1);
    return thursday.difference(jan1).inDays ~/ 7 + 1;
  }

  static List<DateTime> periods(
    ChartMode mode,
    Iterable<Expense> all, {
    DateTime? now,
  }) {
    if (mode == ChartMode.range) return const [];
    final cur = startOf(mode, now ?? DateTime.now());
    var first = shift(mode, cur, mode == ChartMode.year ? -2 : -3);
    var last = cur;
    for (final e in all) {
      final s = startOf(mode, e.date);
      if (s.isBefore(first)) first = s;
      if (s.isAfter(last)) last = s;
    }
    final result = <DateTime>[];
    var p = last;
    while (!p.isBefore(first) && result.length < maxPeriods) {
      result.add(p);
      p = shift(mode, p, -1);
    }
    return result;
  }

  static String periodLabel(ChartMode mode, DateTime p, {DateTime? now}) {
    final cur = startOf(mode, now ?? DateTime.now());
    final prev = shift(mode, cur, -1);
    switch (mode) {
      case ChartMode.week:
        if (p == cur) return 'Tuần này';
        if (p == prev) return 'Tuần trước';
        return 'Tuần ${isoWeek(p)}';
      case ChartMode.year:
        if (p == cur) return 'Năm nay';
        if (p == prev) return 'Năm ngoái';
        return '${p.year}';
      case ChartMode.month:
      case ChartMode.range:
        if (p == cur) return 'Tháng này';
        if (p == prev) return 'Tháng trước';
        return 'thg ${p.month} ${p.year}';
    }
  }

  static String rangeText(DateTime s, DateTime e) =>
      '${s.day} thg ${s.month} - ${e.day} thg ${e.month}';

  static String formatDate(DateTime d) => '${d.day} thg ${d.month}, ${d.year}';

  static List<Expense> filter(
    Iterable<Expense> all, {
    required bool isIncome,
    required ChartMode mode,
    required DateTime selected,
    DateTimeRange? range,
  }) {
    final DateTime s;
    final DateTime e;
    if (mode == ChartMode.range && range != null) {
      s = day(range.start);
      e = day(range.end);
    } else {
      s = selected;
      e = endOf(mode, selected);
    }
    return all.where((x) {
      if (x.isTransfer) return false;
      if (x.isIncome != isIncome) return false;
      final d = day(x.date);
      return !d.isBefore(s) && !d.isAfter(e);
    }).toList();
  }

  static List<MapEntry<String, double>> groupByCategory(List<Expense> items) {
    final primary = CurrencyService.primaryCurrency;
    final map = <String, double>{};
    for (final e in items) {
      final key = BudgetService.categoryOf(e);
      final converted = CurrencyService.toPrimary(
        e.amount,
        from: e.accountCurrencyCode,
      );
      map[key] = CurrencyService.add(map[key] ?? 0, converted, primary);
    }
    return map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  static List<MapEntry<String, double>> legendEntries(
    List<MapEntry<String, double>> sorted,
  ) {
    if (sorted.length <= maxLegend) return sorted;
    final top = sorted.take(maxLegend - 1).toList();
    final other = sorted.skip(maxLegend - 1).fold(0.0, (s, e) => s + e.value);
    return [...top, MapEntry(CategoryStyle.otherName, other)];
  }
}
