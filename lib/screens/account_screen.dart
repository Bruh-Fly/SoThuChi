import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app_routes.dart';
import '../data/accounts/account_icon_catalog.dart';
import '../models/account.dart';
import '../services/account_summary_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../utils/ui_helpers.dart';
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
          Container(
            color: T4.bg,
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
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tài sản ròng (${summary.currencyCode})',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 18),
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AmountText(
            amount: summary.netWorth,
            currencyCode: summary.currencyCode,
            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w400),
          ),
        ),
        if (summary.hasForeignCurrency) ...[
          const SizedBox(height: 6),
          Text(
            'Quy đổi tham khảo sang ${summary.currencyCode} theo tỷ giá trong Cài đặt.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Tài sản',
                amount: summary.assets,
                currencyCode: summary.currencyCode,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _SummaryCard(
                label: 'Nợ phải trả',
                amount: summary.debts,
                currencyCode: summary.currencyCode,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final String currencyCode;
  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 16, 12, 18),
    decoration: BoxDecoration(
      color: const Color(0xfffafafa),
      border: Border.all(color: Colors.black12),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 28,
              decoration: BoxDecoration(
                color: T4.yellow,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AmountText(
            amount: amount,
            currencyCode: currencyCode,
            style: const TextStyle(fontSize: 27),
          ),
        ),
      ],
    ),
  );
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
    final groupTotal = AccountSummaryService.groupTotal(
      accounts,
      primaryCurrency,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              AmountText(
                amount: groupTotal,
                currencyCode: primaryCurrency,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        Container(
          color: Colors.white,
          child: Column(
            children: [
              for (final a in accounts)
                ListTile(
                  leading: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: T4.yellow,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      AccountIconCatalog.iconByCodePoint(a.iconCode),
                      size: 31,
                    ),
                  ),
                  title: Text(a.name, style: const TextStyle(fontSize: 17)),
                  subtitle: Text(
                    '${a.currencyCode} · ${a.currencyName}',
                    style: const TextStyle(color: Colors.black54),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AmountText(
                        amount: a.balance,
                        currencyCode: a.currencyCode,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.black38),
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
  Widget build(BuildContext context) => ElevatedButton.icon(
    onPressed: onTap,
    icon: icon == null
        ? const SizedBox.shrink()
        : Icon(icon, color: Colors.black),
    label: Text(
      label,
      style: const TextStyle(color: Colors.black, fontSize: 15),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
