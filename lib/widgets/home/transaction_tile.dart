import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/expense.dart';
import '../../services/category_service.dart';
import '../../services/currency_service.dart';
import '../../theme/app_colors.dart';
import '../category/category_icon.dart';
import '../common/amount_text.dart';

final DateFormat _tileDateFmt = DateFormat('dd/MM/yyyy');

/// Một dòng giao dịch trên danh sách Trang chủ.
/// Tô màu số tiền theo loại giao dịch (D-04), chống tràn trên màn nhỏ 320dp (D-06), vùng chạm >=48dp.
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
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isIncome = item.isIncome;
    final isTransfer = item.isTransfer;
    final matchedCategory = isTransfer
        ? null
        : CategoryService.find(
            id: item.categoryId,
            name: item.category.isNotEmpty ? item.category : item.title,
            isIncome: isIncome,
          );

    final amountColor = isTransfer
        ? colors.transfer
        : isIncome
        ? colors.income
        : colors.expense;

    return ListTile(
      onTap: onEdit,
      leading: isTransfer
          ? CircleAvatar(
              backgroundColor: colors.transfer.withValues(alpha: 0.16),
              child: Icon(Icons.swap_horiz, color: colors.transfer),
            )
          : matchedCategory != null
          ? CategoryIcon(
              iconId: matchedCategory.iconId,
              colorHex: matchedCategory.colorHex,
              size: 40,
              iconSize: 22,
            )
          : CircleAvatar(
              backgroundColor: amountColor.withValues(alpha: 0.16),
              child: Icon(Icons.monetization_on, color: amountColor),
            ),
      title: Text(
        isTransfer
            ? '${item.accountName} → ${item.transferToAccountName}'
            : (matchedCategory?.name ?? item.title),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        '${_tileDateFmt.format(item.date)}'
        '${isTransfer ? ' · Nhận ${CurrencyService.format(item.transferToAmount, currencyCode: item.transferToCurrencyCode)}' : ''}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 112),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: AmountText(
                amount: item.amount,
                currencyCode: item.accountCurrencyCode,
                prefix: isTransfer ? '' : (isIncome ? '+' : '-'),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: amountColor,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sửa giao dịch',
            onPressed: onEdit,
            icon: Icon(
              Icons.edit,
              color: theme.colorScheme.secondary,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Xóa giao dịch',
            onPressed: onDelete,
            icon: Icon(
              Icons.delete,
              color: theme.colorScheme.error,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
