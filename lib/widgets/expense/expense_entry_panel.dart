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
  final String? validationError;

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
    this.validationError,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
      color: scheme.surfaceContainer,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: Text(
                  selectedAccount?.name ?? 'Không gắn tài khoản',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (selectedAccount != null)
                IconButton(
                  tooltip: 'Bỏ chọn tài khoản',
                  onPressed: onClearAccount,
                  icon: const Icon(Icons.close, size: 20),
                ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    amountDisplay,
                    maxLines: 1,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          TextField(
            controller: noteController,
            onChanged: onNoteChanged,
            onTap: onNoteTap,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 120,
            buildCounter:
                (
                  _, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => null,
            decoration: const InputDecoration(
              hintText: 'Ghi chú: Nhập ghi chú...',
              filled: false,
              border: InputBorder.none,
              isDense: true,
            ),
          ),
          if (validationError != null && validationError!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 2),
              child: Row(
                children: [
                  Icon(Icons.error_outline, size: 16, color: scheme.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      validationError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
