import 'package:hive/hive.dart';
import 'package:flutter/material.dart';

part 'budget.g.dart';

@HiveType(typeId: 2)
class Budget extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String category;

  @HiveField(2)
  double amountLimit;

  @HiveField(3)
  int month;

  @HiveField(4)
  int year;

  Budget({
    required this.id,
    required this.category,
    required this.amountLimit,
    required this.month,
    required this.year,
  });
}

//Trạng thái ngân sách chưa đặt/bình thường/cảnh báo/vượt
enum BudgetStatus { none, normal, warning, exceeded }

//Ngưỡng cảnh báo dùng từ 80% ngân sách trở lên
const double kBudgetWarningRatio = 0.8;

BudgetStatus getBudgetStatus(double spent, double limit) {
  if (limit <= 0) return BudgetStatus.none;
  final ratio = spent / limit;
  if (ratio >= 1.0) return BudgetStatus.exceeded;
  if (ratio >= kBudgetWarningRatio) return BudgetStatus.warning;
  return BudgetStatus.normal;
}

//Trả về màu cảnh báo dựa trên tỷ lệ chi tiêu/ngân sách
Color getBudgetStatusColor(double spent, double limit) {
  switch (getBudgetStatus(spent, limit)) {
    case BudgetStatus.none:     return Colors.grey;
    case BudgetStatus.exceeded: return Colors.red;
    case BudgetStatus.warning:  return Colors.orange;
    case BudgetStatus.normal:   return Colors.green;
  }
}

//Trả về nhãn trạng thái ngân sách
String getBudgetStatusLabel(double spent, double limit) {
  switch (getBudgetStatus(spent, limit)) {
    case BudgetStatus.none:     return 'Chưa đặt ngân sách';
    case BudgetStatus.exceeded: return 'Bội chi';
    case BudgetStatus.warning:  return 'Cảnh báo';
    case BudgetStatus.normal:   return 'An toàn';
  }
}
