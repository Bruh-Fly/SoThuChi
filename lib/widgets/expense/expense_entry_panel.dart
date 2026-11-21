import 'package:flutter/material.dart';

import '../../data/accounts/account_icon_catalog.dart';
import '../../models/account.dart';
import '../../services/currency_service.dart';
import '../../utils/currency_data.dart';

/// Thanh hiển thị tài khoản đang chọn, số tiền đang nhập và ô ghi chú của màn Thêm giao dịch.
class ExpenseEntryPanel extends StatelessWidget {
  final Account? selectedAccount;
  final bool isTransfer;
  final String amountStr;
  final double parsedAmount;
  final TextEditingController noteController;
  final VoidCallback onPickAccount;
  final VoidCallback onClearAccount;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onNoteTap;

  const ExpenseEntryPanel({
    super.key,
    required this.selectedAccount,
    required this.isTransfer,
    required this.amountStr,
    required this.parsedAmount,
    required this.noteController,
    required this.onPickAccount,
    required this.onClearAccount,
    required this.onNoteChanged,
    required this.onNoteTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveCode = CurrencyService.effectiveCode(
      selectedAccount?.currencyCode,
    );
    final amountDisplay = amountStr.endsWith('.')
        ? '${CurrencyService.format(parsedAmount, currencyCode: selectedAccount?.currencyCode, showSymbol: false)}, ${currencyInfo(effectiveCode).symbol}'
        : CurrencyService.format(
            parsedAmount,
            currencyCode: selectedAccount?.currencyCode,
          );

    return Container(
      color: Colors.grey[200],
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: isTransfer ? 'Chọn tài khoản nguồn' : 'Chọn tài khoản',
                onPressed: onPickAccount,
                icon: Icon(
                  selectedAccount == null
                      ? Icons.account_balance_wallet_outlined
                      : AccountIconCatalog.iconByCodePoint(
                          selectedAccount!.iconCode,
                        ),
                  color: Colors.black54,
                ),
              ),
              Expanded(
                child: Text(
                  selectedAccount?.name ?? 'Không gắn tài khoản',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
              if (selectedAccount != null)
                IconButton(
                  tooltip: 'Bỏ chọn tài khoản',
                  onPressed: onClearAccount,
                  icon: const Icon(Icons.close, size: 20),
                ),
              Text(
                amountDisplay,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const Divider(color: Colors.grey),
          TextField(
            controller: noteController,
            onChanged: onNoteChanged,
            onTap: onNoteTap,
            decoration: const InputDecoration(
              hintText: 'Ghi chú: Nhập ghi chú...',
              hintStyle: TextStyle(color: Colors.grey),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}
