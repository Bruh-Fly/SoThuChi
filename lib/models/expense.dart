import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 0)
class Expense extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String category;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  bool isIncome; // Đảm bảo ĐÃ CÓ dòng này và đúng id là 4

  @HiveField(5)
  String note;

  @HiveField(6)
  String accountName;

  Expense({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome, // Đảm bảo ĐÃ CÓ dòng này trong Constructor
    this.note = '',
    this.accountName = '',
  });
}
