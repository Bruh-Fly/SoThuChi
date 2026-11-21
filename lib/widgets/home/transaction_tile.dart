import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/expense.dart';
import '../../services/category_service.dart';
import '../../services/currency_service.dart';
import '../category/category_icon.dart';
import '../common/amount_text.dart';

final DateFormat _tileDateFmt = DateFormat('dd/MM/yyyy');

/// Một dòng giao dịch trên danh sách Trang chủ.
class TransactionTile extends StatelessWidget {
  final Expense item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TransactionTile({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = item.isIncome;
    final isTransfer = item.isTransfer;
    final matchedCategory = isTransfer
        ? null
        : CategoryService.find(
            id: item.categoryId,
            name: item.category.isNotEmpty ? item.category : item.title,
            isIncome: isIncome,
          );

    return ListTile(
      leading: isTransfer
          ? CircleAvatar(
              backgroundColor: Colors.blueGrey[100],
              child: const Icon(Icons.swap_horiz, color: Colors.blueGrey),
            )
          : matchedCategory != null
          ? CategoryIcon(
              iconId: matchedCategory.iconId,
              colorHex: matchedCategory.colorHex,
              size: 40,
              iconSize: 22,
            )
          : CircleAvatar(
              backgroundColor: isIncome ? Colors.pink[100] : Colors.orange[100],
              child: Icon(
                Icons.monetization_on,
                color: isIncome ? Colors.pink : Colors.orange,
              ),
            ),
      title: Text(
        isTransfer
            ? '${item.accountName} → ${item.transferToAccountName}'
            : (matchedCategory?.name ?? item.title),
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        '${_tileDateFmt.format(item.date)}'
        '${isTransfer ? ' · Nhận ${CurrencyService.format(item.transferToAmount, currencyCode: item.transferToCurrencyCode)}' : ''}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AmountText(
            amount: item.amount,
            currencyCode: item.accountCurrencyCode,
            prefix: isTransfer || isIncome ? '' : '-',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          IconButton(
            tooltip: 'Sửa giao dịch',
            onPressed: onEdit,
            icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
          ),
          IconButton(
            tooltip: 'Xóa giao dịch',
            onPressed: onDelete,
            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
          ),
        ],
      ),
    );
  }
}
