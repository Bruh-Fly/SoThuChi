// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AccountAdapter extends TypeAdapter<Account> {
  @override
  final int typeId = 1;

  @override
  Account read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Account(
      id: fields[0] as String,
      name: fields[1] as String,
      type: fields[2] as String,
      currencyCode: fields[3] as String,
      currencyName: fields[4] as String,
      currencySymbol: fields[5] as String,
      balance: fields[6] as double,
      iconCode: fields[7] as int,
      includeInTotal: fields[8] as bool,
      note: fields[9] as String,
      isLiability: fields[10] as bool,
      pinned: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Account obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.currencyCode)
      ..writeByte(4)
      ..write(obj.currencyName)
      ..writeByte(5)
      ..write(obj.currencySymbol)
      ..writeByte(6)
      ..write(obj.balance)
      ..writeByte(7)
      ..write(obj.iconCode)
      ..writeByte(8)
      ..write(obj.includeInTotal)
      ..writeByte(9)
      ..write(obj.note)
      ..writeByte(10)
      ..write(obj.isLiability)
      ..writeByte(11)
      ..write(obj.pinned);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccountAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
