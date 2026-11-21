import 'package:flutter/material.dart';

import '../../models/account.dart';
import '../account/account_selection_card.dart';

/// Khung chọn tài khoản nguồn -> tài khoản đích cho tab Chuyển khoản.
class TransferAccountsView extends StatelessWidget {
  final Account? sourceAccount;
  final Account? targetAccount;
  final VoidCallback onPickSource;
  final VoidCallback onPickTarget;

  const TransferAccountsView({
    super.key,
    required this.sourceAccount,
    required this.targetAccount,
    required this.onPickSource,
    required this.onPickTarget,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            Expanded(
              child: AccountSelectionCard(
                account: sourceAccount,
                emptyLabel: 'Lựa chọn',
                onTap: onPickSource,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.arrow_forward, size: 32),
            ),
            Expanded(
              child: AccountSelectionCard(
                account: targetAccount,
                emptyLabel: 'Lựa chọn',
                onTap: onPickTarget,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
