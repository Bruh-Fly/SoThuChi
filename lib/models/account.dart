import 'package:hive/hive.dart';

part 'account.g.dart';

@HiveType(typeId: 1)
class Account extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String type;
  @HiveField(3)
  String currencyCode;
  @HiveField(4)
  String currencyName;
  @HiveField(5)
  String currencySymbol;
  @HiveField(6)
  double balance;
  @HiveField(7)
  int iconCode;
  @HiveField(8)
  bool includeInTotal;
  @HiveField(9)
  String note;
  @HiveField(10)
  bool isLiability;
  @HiveField(11)
  bool pinned;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.currencyCode,
    required this.currencyName,
    required this.currencySymbol,
    required this.balance,
    required this.iconCode,
    this.includeInTotal = true,
    this.note = '',
    this.isLiability = false,
    this.pinned = false,
  });
}
