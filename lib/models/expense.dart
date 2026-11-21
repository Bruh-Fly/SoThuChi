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

  @HiveField(7, defaultValue: '')
  String categoryId;

  @HiveField(8, defaultValue: '')
  String transactionType;

  @HiveField(9, defaultValue: '')
  String accountId;

  @HiveField(10, defaultValue: '')
  String transferToAccountId;

  @HiveField(11, defaultValue: '')
  String transferToAccountName;

  @HiveField(12, defaultValue: 0.0)
  double transferToAmount;

  @HiveField(13, defaultValue: '')
  String accountCurrencyCode;

  @HiveField(14, defaultValue: '')
  String transferToCurrencyCode;

  bool get isTransfer => transactionType == 'transfer';
  bool get isExpense => !isIncome && !isTransfer;

  Expense({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome, // Đảm bảo ĐÃ CÓ dòng này trong Constructor
    this.categoryId = '',
    this.note = '',
    this.accountName = '',
    this.accountId = '',
    this.transferToAccountId = '',
    this.transferToAccountName = '',
    this.transferToAmount = 0,
    this.accountCurrencyCode = '',
    this.transferToCurrencyCode = '',
    String? transactionType,
  }) : transactionType = transactionType ?? (isIncome ? 'income' : 'expense');
}
