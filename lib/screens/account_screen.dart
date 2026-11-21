import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app_routes.dart';
import '../data/accounts/account_icon_catalog.dart';
import '../models/account.dart';
import '../services/account_summary_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common/amount_text.dart';
import '../widgets/common/empty_state.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      CurrencyService.listenable,
      HiveService.getAccountBox().listenable(),
    ]),
    builder: (context, _) {
      final accounts = HiveService.getAccountBox().values.toList();
      final summary = AccountSummaryService.summarize(accounts);
      return Column(
        children: [
          _AccountSummary(summary: summary),
          Expanded(
            child: accounts.isEmpty
                ? const EmptyState(message: 'Chưa có tài khoản nào')
                : ListView(
                    padding: const EdgeInsets.only(bottom: 12),
                    children: [
                      for (final entry in summary.grouped.entries)
                        _AccountGroup(
                          title: entry.key,
                          accounts: entry.value,
                          primaryCurrency: summary.currencyCode,
                        ),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: 'Thêm tài khoản',
                    icon: Icons.add,
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.addAccount),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    label: 'Quản lý tài khoản',
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.manageAccounts),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _AccountSummary extends StatelessWidget {
  final AccountPortfolioSummary summary;
  const _AccountSummary({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tài sản ròng (${summary.currencyCode})',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AmountText(
              amount: summary.netWorth,
              currencyCode: summary.currencyCode,
              style: theme.textTheme.displaySmall,
            ),
          ),
          if (summary.hasForeignCurrency) ...[
            const SizedBox(height: 6),
            Text(
              'Quy đổi tham khảo sang ${summary.currencyCode} theo tỷ giá trong Cài đặt.',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Tài sản',
                  amount: summary.assets,
                  currencyCode: summary.currencyCode,
                  valueColor: colors.income,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _SummaryCard(
                  label: 'Nợ phải trả',
                  amount: summary.debts,
                  currencyCode: summary.currencyCode,
                  valueColor: colors.expense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final String currencyCode;
  final Color valueColor;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.currencyCode,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 22,
                decoration: BoxDecoration(
                  color: colors.brandYellow,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AmountText(
              amount: amount,
              currencyCode: currencyCode,
              style: theme.textTheme.headlineSmall?.copyWith(color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountGroup extends StatelessWidget {
  final String title;
  final List<Account> accounts;
  final String primaryCurrency;
  const _AccountGroup({
    required this.title,
    required this.accounts,
    required this.primaryCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final groupTotal = AccountSummaryService.groupTotal(
      accounts,
      primaryCurrency,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              AmountText(
                amount: groupTotal,
                currencyCode: primaryCurrency,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Container(
          color: scheme.surface,
          child: Column(
            children: [
              for (final a in accounts)
                ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.brandYellow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      AccountIconCatalog.iconByCodePoint(a.iconCode),
                      size: 26,
                      color: colors.onBrandYellow,
                    ),
                  ),
                  title: Text(a.name, style: theme.textTheme.bodyLarge),
                  subtitle: Text(
                    '${a.currencyCode} · ${a.currencyName}',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AmountText(
                        amount: a.balance,
                        currencyCode: a.currencyCode,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: a.balance < 0
                              ? colors.expense
                              : scheme.onSurface,
                        ),
                      ),
                      Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.addAccount,
                    arguments: AddAccountArgs(account: a),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  const _ActionButton({required this.label, this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
      style: ElevatedButton.styleFrom(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      ),
    );
  }
}
