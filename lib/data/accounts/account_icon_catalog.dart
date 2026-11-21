import 'package:flutter/material.dart';

class AccountIconDefinition {
  final String id;
  final String label;
  final IconData icon;
  const AccountIconDefinition(this.id, this.label, this.icon);
}

class AccountIconCatalog {
  static const List<AccountIconDefinition> all = [
    AccountIconDefinition(
      'wallet',
      'Ví tiền',
      Icons.account_balance_wallet_outlined,
    ),
    AccountIconDefinition('cash', 'Tiền mặt', Icons.payments_outlined),
    AccountIconDefinition(
      'debit_card',
      'Thẻ ghi nợ',
      Icons.credit_card_outlined,
    ),
    AccountIconDefinition(
      'credit_card',
      'Thẻ tín dụng',
      Icons.credit_score_outlined,
    ),
    AccountIconDefinition('bank', 'Ngân hàng', Icons.account_balance_outlined),
    AccountIconDefinition('investment', 'Đầu tư', Icons.trending_up),
    AccountIconDefinition('receivable', 'Khoản phải thu', Icons.call_received),
    AccountIconDefinition('payable', 'Khoản phải trả', Icons.call_made),
    AccountIconDefinition('savings', 'Tiết kiệm', Icons.savings_outlined),
    AccountIconDefinition('money', 'Tiền tệ', Icons.attach_money),
    AccountIconDefinition('euro', 'Euro', Icons.euro),
    AccountIconDefinition('pound', 'Bảng Anh', Icons.currency_pound),
    AccountIconDefinition('yen', 'Yên Nhật', Icons.currency_yen),
    AccountIconDefinition('lock', 'Tài khoản riêng', Icons.lock_outline),
  ];

  static IconData forType(String type) => switch (type) {
    'Tiền mặt' => iconById('cash'),
    'Thẻ ghi nợ' => iconById('debit_card'),
    'Thẻ tín dụng' => iconById('credit_card'),
    'Đầu tư' => iconById('investment'),
    'Nợ tôi / Khoản phải thu' => iconById('receivable'),
    'Tôi nợ / Khoản phải trả' => iconById('payable'),
    _ => iconById('wallet'),
  };

  static IconData iconById(String id) {
    for (final item in all) {
      if (item.id == id) return item.icon;
    }
    return Icons.wallet;
  }

  static IconData iconByCodePoint(int codePoint) {
    for (final item in all) {
      if (item.icon.codePoint == codePoint) return item.icon;
    }
    return Icons.wallet;
  }

  static String labelByCodePoint(int codePoint) {
    for (final item in all) {
      if (item.icon.codePoint == codePoint) return item.label;
    }
    return 'Ví tiền';
  }
}
