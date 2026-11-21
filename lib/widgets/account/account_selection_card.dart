import 'package:flutter/material.dart';

import '../../data/accounts/account_icon_catalog.dart';
import '../../models/account.dart';
import '../../theme/app_colors.dart';
import '../common/amount_text.dart';

class AccountSelectionCard extends StatelessWidget {
  final Account? account;
  final String emptyLabel;
  final VoidCallback onTap;

  const AccountSelectionCard({
    super.key,
    required this.account,
    required this.emptyLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SizedBox(
          height: 158,
          child: Center(
            child: account == null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: colors.brandYellow,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Icon(
                          Icons.add,
                          size: 40,
                          color: colors.onBrandYellow,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(emptyLabel, style: theme.textTheme.titleSmall),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: colors.brandYellow,
                          child: Icon(
                            AccountIconCatalog.iconByCodePoint(
                              account!.iconCode,
                            ),
                            size: 28,
                            color: colors.onBrandYellow,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          account!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AmountText(
                            amount: account!.balance,
                            currencyCode: account!.currencyCode,
                            maxLines: 1,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
