import 'package:flutter/material.dart';

import '../models/expense.dart';

class SearchFilterCriteria {
  final String query;
  final DateTimeRange? range;
  final String? category;
  final String? account;
  final bool? isIncome;
  final double? minAmount;
  final double? maxAmount;

  const SearchFilterCriteria({
    this.query = '',
    this.range,
    this.category,
    this.account,
    this.isIncome,
    this.minAmount,
    this.maxAmount,
  });

  bool get hasActiveFilters =>
      range != null ||
      category != null ||
      account != null ||
      isIncome != null ||
      minAmount != null ||
      maxAmount != null;
}

/// Logic tìm kiếm và lọc giao dịch tách khỏi UI để dễ tái sử dụng và unit test.
class TransactionSearchService {
  TransactionSearchService._();

  static List<Expense> filter(
    Iterable<Expense> all,
    SearchFilterCriteria criteria,
  ) {
    final query = criteria.query.trim().toLowerCase();
    final range = criteria.range;

    return all.where((e) {
      final textMatch =
          query.isEmpty ||
          [
            e.title,
            e.note,
            e.category,
          ].any((s) => s.toLowerCase().contains(query));
      final dateMatch =
          range == null ||
          (!e.date.isBefore(
                DateTime(range.start.year, range.start.month, range.start.day),
              ) &&
              !e.date.isAfter(
                DateTime(
                  range.end.year,
                  range.end.month,
                  range.end.day,
                  23,
                  59,
                  59,
                ),
              ));
      return textMatch &&
          dateMatch &&
          (criteria.category == null || e.category == criteria.category) &&
          (criteria.account == null ||
              e.accountName == criteria.account ||
              e.transferToAccountName == criteria.account) &&
          (criteria.isIncome == null ||
              (!e.isTransfer && e.isIncome == criteria.isIncome)) &&
          (criteria.minAmount == null || e.amount >= criteria.minAmount!) &&
          (criteria.maxAmount == null || e.amount <= criteria.maxAmount!);
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}
