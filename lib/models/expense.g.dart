// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ExpenseAdapter extends TypeAdapter<Expense> {
  @override
  final int typeId = 0;

  @override
  Expense read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Expense(
      title: fields[0] as String,
      amount: fields[1] as double,
      category: fields[2] as String,
      date: fields[3] as DateTime,
      isIncome: fields[4] as bool,
      categoryId: fields[7] == null ? '' : fields[7] as String,
      note: fields[5] as String,
      accountName: fields[6] as String,
      accountId: fields[9] == null ? '' : fields[9] as String,
      transferToAccountId: fields[10] == null ? '' : fields[10] as String,
      transferToAccountName: fields[11] == null ? '' : fields[11] as String,
      transferToAmount: fields[12] == null ? 0.0 : fields[12] as double,
      accountCurrencyCode: fields[13] == null ? '' : fields[13] as String,
      transferToCurrencyCode: fields[14] == null ? '' : fields[14] as String,
      transactionType: fields[8] == null ? '' : fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Expense obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.isIncome)
      ..writeByte(5)
      ..write(obj.note)
      ..writeByte(6)
      ..write(obj.accountName)
      ..writeByte(7)
      ..write(obj.categoryId)
      ..writeByte(8)
      ..write(obj.transactionType)
      ..writeByte(9)
      ..write(obj.accountId)
      ..writeByte(10)
      ..write(obj.transferToAccountId)
      ..writeByte(11)
      ..write(obj.transferToAccountName)
      ..writeByte(12)
      ..write(obj.transferToAmount)
      ..writeByte(13)
      ..write(obj.accountCurrencyCode)
      ..writeByte(14)
      ..write(obj.transferToCurrencyCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
