import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/services/account_summary_service.dart';
import 'package:money_checker/services/currency_service.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('account-summary-');
    Hive.init(tempDirectory.path);
    await Hive.openBox<dynamic>('app_settings');
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  test('tính đúng Tài sản, Nợ phải trả, Tài sản ròng và tôn trọng includeInTotal', () async {
    await CurrencyService.setPrimaryCurrency('VND');
    await CurrencyService.setCustomRateToPrimary('USD', 25000);

    final accounts = [
      Account(
        id: '1',
        name: 'Tiền mặt',
        type: 'Tiền mặt',
        currencyCode: 'VND',
        currencyName: 'VND',
        currencySymbol: '₫',
        balance: 1000000,
        iconCode: Icons.wallet.codePoint,
      ),
      Account(
        id: '2',
        name: 'Ví USD',
        type: 'Tài khoản ảo',
        currencyCode: 'USD',
        currencyName: 'USD',
        currencySymbol: '\$',
        balance: 20,
        iconCode: Icons.wallet.codePoint,
      ),
      Account(
        id: '3',
        name: 'Thẻ tín dụng',
        type: 'Thẻ tín dụng',
        currencyCode: 'VND',
        currencyName: 'VND',
        currencySymbol: '₫',
        balance: 300000,
        iconCode: Icons.credit_card.codePoint,
        isLiability: true,
      ),
      Account(
        id: '4',
        name: 'Không tính tổng',
        type: 'Tiền mặt',
        currencyCode: 'VND',
        currencyName: 'VND',
        currencySymbol: '₫',
        balance: 5000000,
        iconCode: Icons.wallet.codePoint,
        includeInTotal: false,
      ),
    ];

    final summary = AccountSummaryService.summarize(accounts);
    expect(summary.currencyCode, 'VND');
    expect(summary.hasForeignCurrency, isTrue);
    expect(summary.assets, 1500000); // 1.000.000 + 20 * 25.000
    expect(summary.debts, 300000);
    expect(summary.netWorth, 1200000);
    expect(summary.grouped['Tiền mặt']!.length, 2);
  });
}
