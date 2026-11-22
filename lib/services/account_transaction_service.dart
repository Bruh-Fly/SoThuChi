import 'dart:async';

import '../models/account.dart';
import '../models/expense.dart';
import 'currency_service.dart';
import 'hive_service.dart';

class InsufficientTransferBalanceException implements Exception {
  final String message;
  const InsufficientTransferBalanceException(this.message);
  @override
  String toString() => message;
}

class AccountTransactionService {
  AccountTransactionService._();

  static Future<void> _queue = Future<void>.value();

  static Future<T> _serialized<T>(Future<T> Function() operation) {
    final result = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        result.complete(await operation());
      } catch (error, stackTrace) {
        result.completeError(error, stackTrace);
      }
    });
    return result.future;
  }

  /// Saves an ordinary expense or income and applies its account balance effect.
  /// Returns true when the resulting expense account balance is negative.
  static Future<bool> save(Expense value, {Expense? existing}) =>
      _serialized(() => _save(value, existing: existing));

  static Future<Expense> transfer({
    required String sourceAccountId,
    required String targetAccountId,
    required double amount,
    required DateTime date,
    required String note,
    Expense? existing,
  }) => _serialized(() async {
    if (sourceAccountId == targetAccountId) {
      throw const InsufficientTransferBalanceException(
        'Tài khoản nguồn và đích phải khác nhau.',
      );
    }
    if (amount <= 0 || !amount.isFinite) {
      throw const InsufficientTransferBalanceException(
        'Vui lòng nhập số tiền chuyển lớn hơn 0.',
      );
    }
    final source = _account(sourceAccountId);
    final target = _account(targetAccountId);
    if (source.currencyCode != target.currencyCode &&
        (!CurrencyService.hasRate(source.currencyCode) ||
            !CurrencyService.hasRate(target.currencyCode))) {
      throw const InsufficientTransferBalanceException(
        'Chưa có tỷ giá tham chiếu cho loại tiền tệ đã chọn.',
      );
    }
    final normalizedAmount = CurrencyService.round(amount, source.currencyCode);
    final targetAmount = source.currencyCode == target.currencyCode
        ? normalizedAmount
        : CurrencyService.convert(
            normalizedAmount,
            from: source.currencyCode,
            to: target.currencyCode,
          );
    if (targetAmount <= 0 || !targetAmount.isFinite) {
      throw const InsufficientTransferBalanceException(
        'Không thể quy đổi số tiền giữa hai loại tiền tệ này.',
      );
    }

    final value = Expense(
      title: 'Chuyển khoản',
      amount: normalizedAmount,
      category: 'Chuyển khoản',
      date: date,
      isIncome: false,
      note: note.trim(),
      accountName: source.name,
      accountId: source.id,
      transactionType: 'transfer',
      transferToAccountId: target.id,
      transferToAccountName: target.name,
      transferToAmount: targetAmount,
      accountCurrencyCode: source.currencyCode,
      transferToCurrencyCode: target.currencyCode,
    );
    final changes = _balanceChanges(existing, value);
    final balances = _projectBalances(changes);
    if ((balances[source.id] ?? source.balance) < 0) {
      throw InsufficientTransferBalanceException(
        'Số dư ${source.name} không đủ để chuyển khoản.',
      );
    }
    await _persist(value, existing, changes);
    return existing ?? value;
  });

  static Future<void> delete(Expense expense) => _serialized(() async {
    final changes = _balanceChanges(expense, null);
    await _persistDelete(expense, changes);
  });

  /// Tạo bản sao độc lập (không gắn Hive box) dùng cho hoàn tác (Undo) sau khi xóa.
  static Expense snapshot(Expense expense) => _copy(expense);

  /// Khôi phục một giao dịch đã xóa từ bản sao `snapshot` và áp dụng lại số dư ví.
  static Future<void> restore(Expense snapshot) => _serialized(() async {
    final copy = _copy(snapshot);
    final changes = _balanceChanges(null, copy);
    await _persist(copy, null, changes);
  });

  static bool accountIsUsed(String accountId) =>
      HiveService.getBox().values.any(
        (expense) =>
            expense.accountId == accountId ||
            expense.transferToAccountId == accountId,
      );

  static Future<bool> _save(Expense value, {Expense? existing}) async {
    if (value.isTransfer) {
      throw ArgumentError('Dùng transfer() để lưu giao dịch chuyển khoản.');
    }
    if (value.amount <= 0 || !value.amount.isFinite) {
      throw ArgumentError('Số tiền giao dịch không hợp lệ.');
    }
    if (value.accountId.isNotEmpty) {
      final account = _account(value.accountId);
      value.accountName = account.name;
      value.accountCurrencyCode = account.currencyCode;
    } else {
      value.accountName = '';
      value.accountCurrencyCode = '';
    }
    value.transferToAccountId = '';
    value.transferToAccountName = '';
    value.transferToAmount = 0;
    value.transferToCurrencyCode = '';
    value.transactionType = value.isIncome ? 'income' : 'expense';

    final changes = _balanceChanges(existing, value);
    final balances = _projectBalances(changes);
    final overdrawn =
        value.isExpense &&
        value.accountId.isNotEmpty &&
        (balances[value.accountId] ?? _account(value.accountId).balance) < 0;
    await _persist(value, existing, changes);
    return overdrawn;
  }

  static Account _account(String id) {
    for (final account in HiveService.getAccountBox().values) {
      if (account.id == id) return account;
    }
    throw StateError('Không tìm thấy tài khoản đã chọn.');
  }

  static Map<String, double> _balanceChanges(Expense? previous, Expense? next) {
    final changes = <String, double>{};
    if (previous != null) _addEffect(changes, previous, -1);
    if (next != null) _addEffect(changes, next, 1);
    changes.removeWhere((_, delta) => delta == 0);
    return changes;
  }

  static void _addEffect(
    Map<String, double> changes,
    Expense expense,
    double direction,
  ) {
    if (expense.isTransfer) {
      if (expense.accountId.isNotEmpty) {
        changes.update(
          expense.accountId,
          (value) => value - expense.amount * direction,
          ifAbsent: () => -expense.amount * direction,
        );
      }
      if (expense.transferToAccountId.isNotEmpty) {
        changes.update(
          expense.transferToAccountId,
          (value) => value + expense.transferToAmount * direction,
          ifAbsent: () => expense.transferToAmount * direction,
        );
      }
    } else if (expense.accountId.isNotEmpty) {
      final effect = expense.isIncome ? expense.amount : -expense.amount;
      changes.update(
        expense.accountId,
        (value) => value + effect * direction,
        ifAbsent: () => effect * direction,
      );
    }
  }

  static Map<String, double> _projectBalances(Map<String, double> changes) {
    final projected = <String, double>{};
    for (final entry in changes.entries) {
      projected[entry.key] = _account(entry.key).balance + entry.value;
    }
    return projected;
  }

  static Future<void> _persist(
    Expense value,
    Expense? existing,
    Map<String, double> changes,
  ) async {
    final accounts = <String, Account>{};
    final oldBalances = <String, double>{};
    for (final id in changes.keys) {
      final account = _account(id);
      accounts[id] = account;
      oldBalances[id] = account.balance;
    }
    final oldValue = existing == null ? null : _copy(existing);
    try {
      for (final entry in changes.entries) {
        final account = accounts[entry.key]!;
        account.balance = CurrencyService.round(
          account.balance + entry.value,
          account.currencyCode,
        );
        await account.save();
      }
      if (existing == null) {
        await HiveService.getBox().add(value);
      } else {
        _copyInto(value, existing);
        await existing.save();
      }
    } catch (_) {
      for (final entry in oldBalances.entries) {
        final account = accounts[entry.key]!;
        account.balance = entry.value;
        try {
          await account.save();
        } catch (_) {
          // Restore every remaining record even if one storage rollback fails.
        }
      }
      if (existing != null && oldValue != null) {
        _copyInto(oldValue, existing);
        try {
          await existing.save();
        } catch (_) {
          // Preserve the original failure while keeping the in-memory object restored.
        }
      } else if (value.isInBox) {
        try {
          await value.delete();
        } catch (_) {
          // Best-effort rollback for a failed cross-box save.
        }
      }
      rethrow;
    }
  }

  static Future<void> _persistDelete(
    Expense expense,
    Map<String, double> changes,
  ) async {
    final accounts = <String, Account>{};
    final oldBalances = <String, double>{};
    for (final id in changes.keys) {
      final account = _account(id);
      accounts[id] = account;
      oldBalances[id] = account.balance;
    }
    try {
      for (final entry in changes.entries) {
        final account = accounts[entry.key]!;
        account.balance = CurrencyService.round(
          account.balance + entry.value,
          account.currencyCode,
        );
        await account.save();
      }
      await expense.delete();
    } catch (_) {
      for (final entry in oldBalances.entries) {
        final account = accounts[entry.key]!;
        account.balance = entry.value;
        try {
          await account.save();
        } catch (_) {
          // Continue restoring other account balances.
        }
      }
      rethrow;
    }
  }

  static Expense _copy(Expense value) => Expense(
    title: value.title,
    amount: value.amount,
    category: value.category,
    date: value.date,
    isIncome: value.isIncome,
    categoryId: value.categoryId,
    note: value.note,
    accountName: value.accountName,
    accountId: value.accountId,
    transactionType: value.transactionType,
    transferToAccountId: value.transferToAccountId,
    transferToAccountName: value.transferToAccountName,
    transferToAmount: value.transferToAmount,
    accountCurrencyCode: value.accountCurrencyCode,
    transferToCurrencyCode: value.transferToCurrencyCode,
  );

  static void _copyInto(Expense from, Expense to) {
    to.title = from.title;
    to.amount = from.amount;
    to.category = from.category;
    to.date = from.date;
    to.isIncome = from.isIncome;
    to.categoryId = from.categoryId;
    to.note = from.note;
    to.accountName = from.accountName;
    to.accountId = from.accountId;
    to.transactionType = from.transactionType;
    to.transferToAccountId = from.transferToAccountId;
    to.transferToAccountName = from.transferToAccountName;
    to.transferToAmount = from.transferToAmount;
    to.accountCurrencyCode = from.accountCurrencyCode;
    to.transferToCurrencyCode = from.transferToCurrencyCode;
  }
}
