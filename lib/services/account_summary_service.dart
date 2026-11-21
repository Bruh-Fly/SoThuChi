import '../models/account.dart';
import 'currency_service.dart';

class AccountPortfolioSummary {
  final double assets;
  final double debts;
  final String currencyCode;
  final bool hasForeignCurrency;
  final Map<String, List<Account>> grouped;

  const AccountPortfolioSummary({
    required this.assets,
    required this.debts,
    required this.currencyCode,
    required this.hasForeignCurrency,
    required this.grouped,
  });

  double get netWorth => CurrencyService.subtract(assets, debts, currencyCode);
}

/// Logic tổng hợp Tài sản / Nợ phải trả / Tài sản ròng và gom nhóm tài khoản.
class AccountSummaryService {
  AccountSummaryService._();

  static AccountPortfolioSummary summarize(Iterable<Account> accounts) {
    final primary = CurrencyService.primaryCurrency;
    var assets = 0.0;
    var debts = 0.0;
    var hasForeign = false;
    final grouped = <String, List<Account>>{};

    for (final a in accounts) {
      (grouped[a.type] ??= []).add(a);
      if (!a.includeInTotal) continue;
      if (CurrencyService.effectiveCode(a.currencyCode) != primary) {
        hasForeign = true;
      }
      final converted = CurrencyService.toPrimary(
        a.isLiability ? a.balance.abs() : a.balance,
        from: a.currencyCode,
      );
      if (a.isLiability) {
        debts = CurrencyService.add(debts, converted, primary);
      } else {
        assets = CurrencyService.add(assets, converted, primary);
      }
    }

    return AccountPortfolioSummary(
      assets: assets,
      debts: debts,
      currencyCode: primary,
      hasForeignCurrency: hasForeign,
      grouped: grouped,
    );
  }

  static double groupTotal(List<Account> accounts, String primaryCurrency) {
    var total = 0.0;
    for (final a in accounts) {
      final converted = CurrencyService.convert(
        a.balance,
        from: a.currencyCode,
        to: primaryCurrency,
      );
      total = CurrencyService.add(total, converted, primaryCurrency);
    }
    return total;
  }
}
