import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/models/account.dart';
import 'package:money_checker/models/budget.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/account_transaction_service.dart';
import 'package:money_checker/services/budget_service.dart';
import 'package:money_checker/services/hive_service.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('account-ledger-');
    Hive.init(tempDirectory.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AccountAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    await Hive.openBox<Expense>(HiveService.boxName);
    await Hive.openBox<Account>('account_box');
    await Hive.openBox<Budget>('budget_box');
    await Hive.openBox<dynamic>('app_settings');
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  Future<Account> addAccount(
    String id,
    double balance, {
    String code = 'VND',
  }) async {
    final account = Account(
      id: id,
      name: id,
      type: 'Mặc định',
      currencyCode: code,
      currencyName: code,
      currencySymbol: code,
      balance: balance,
      iconCode: 0,
    );
    await HiveService.getAccountBox().add(account);
    return account;
  }

  Expense makeExpense({
    required double amount,
    required bool isIncome,
    String accountId = '',
  }) => Expense(
    title: isIncome ? 'Lương' : 'Ăn uống',
    amount: amount,
    category: isIncome ? 'Lương' : 'Ăn uống',
    date: DateTime(2026, 11, 20),
    isIncome: isIncome,
    accountId: accountId,
  );

  test(
    'optional account keeps transactions and totals without account effect',
    () async {
      final income = makeExpense(amount: 250, isIncome: true);
      await AccountTransactionService.save(income);

      expect(HiveService.getBox().length, 1);
      expect(income.accountId, isEmpty);
      expect(BudgetService.totalIncome([income], 11, 2026), 250);
    },
  );

  test(
    'income and expense update balances, including overdraw and delete',
    () async {
      final account = await addAccount('cash', 100);
      final income = makeExpense(
        amount: 50,
        isIncome: true,
        accountId: account.id,
      );
      await AccountTransactionService.save(income);
      expect(account.balance, 150);

      final expense = makeExpense(
        amount: 180,
        isIncome: false,
        accountId: account.id,
      );
      expect(await AccountTransactionService.save(expense), isTrue);
      expect(account.balance, -30);
      expect(BudgetService.totalExpense([expense], 11, 2026), 180);

      await AccountTransactionService.delete(expense);
      expect(account.balance, 150);
      await AccountTransactionService.delete(income);
      expect(account.balance, 100);
    },
  );

  test('editing an expense with unchanged amount remains safe', () async {
    final account = await addAccount('cash', 90);
    final expense = makeExpense(
      amount: 120,
      isIncome: false,
      accountId: account.id,
    );
    await AccountTransactionService.save(expense);
    expect(account.balance, -30);

    expect(
      await AccountTransactionService.save(expense, existing: expense),
      isTrue,
    );
    expect(account.balance, -30);
  });

  test('editing a transaction reverses its previous account effect', () async {
    final cash = await addAccount('cash', 500);
    final bank = await addAccount('bank', 1000);
    final expense = makeExpense(
      amount: 100,
      isIncome: false,
      accountId: cash.id,
    );
    await AccountTransactionService.save(expense);
    expect(cash.balance, 400);

    final revised = makeExpense(
      amount: 250,
      isIncome: true,
      accountId: bank.id,
    );
    await AccountTransactionService.save(revised, existing: expense);
    expect(cash.balance, 500);
    expect(bank.balance, 1250);
    expect(expense.isIncome, isTrue);
    expect(expense.amount, 250);
  });

  test(
    'transfer moves money and does not affect income, expense or budget totals',
    () async {
      final source = await addAccount('source', 1000);
      final target = await addAccount('target', 200);
      final transfer = await AccountTransactionService.transfer(
        sourceAccountId: source.id,
        targetAccountId: target.id,
        amount: 300,
        date: DateTime(2026, 11, 20),
        note: '',
      );

      expect(source.balance, 700);
      expect(target.balance, 500);
      expect(transfer.isTransfer, isTrue);
      expect(transfer.isIncome, isFalse);
      expect(transfer.isExpense, isFalse);
      expect(BudgetService.totalExpense([transfer], 11, 2026), 0);
      expect(BudgetService.totalIncome([transfer], 11, 2026), 0);
      expect(AccountTransactionService.accountIsUsed(source.id), isTrue);

      await AccountTransactionService.delete(transfer);
      expect(source.balance, 1000);
      expect(target.balance, 200);
    },
  );

  test(
    'cross-currency transfer uses the offline currency reference rate',
    () async {
      final source = await addAccount('usd', 100, code: 'USD');
      final target = await addAccount('vnd', 0, code: 'VND');
      final transfer = await AccountTransactionService.transfer(
        sourceAccountId: source.id,
        targetAccountId: target.id,
        amount: 1,
        date: DateTime(2026, 11, 20),
        note: '',
      );

      expect(transfer.transferToAmount, 25641);
      expect(target.balance, 25641);

      // Chuyển ngược VND -> USD phải giữ phần cent (2 chữ số thập phân)
      final reverse = await AccountTransactionService.transfer(
        sourceAccountId: target.id,
        targetAccountId: source.id,
        amount: 10000,
        date: DateTime(2026, 11, 21),
        note: '',
      );
      expect(reverse.transferToAmount, 0.39);
      expect(source.balance, 99.39);
    },
  );

  test(
    'transfer rejects same account and insufficient source balance',
    () async {
      final source = await addAccount('source', 100);
      await expectLater(
        AccountTransactionService.transfer(
          sourceAccountId: source.id,
          targetAccountId: source.id,
          amount: 10,
          date: DateTime(2026, 11, 20),
          note: '',
        ),
        throwsA(isA<InsufficientTransferBalanceException>()),
      );
      await expectLater(
        AccountTransactionService.transfer(
          sourceAccountId: source.id,
          targetAccountId: 'missing',
          amount: 200,
          date: DateTime(2026, 11, 20),
          note: '',
        ),
        throwsA(isA<StateError>()),
      );
      expect(source.balance, 100);
      expect(HiveService.getBox(), isEmpty);
    },
  );

  test(
    'E-02: snapshot + delete + restore khôi phục đúng cả giao dịch và số dư ví (chi tiêu & chuyển khoản)',
    () async {
      final source = await addAccount('source', 500);
      final target = await addAccount('target', 100);

      final expense = Expense(
        title: 'Ăn tối',
        amount: 120,
        category: 'Ăn uống',
        date: DateTime(2026, 11, 20),
        isIncome: false,
        accountId: source.id,
      );
      await AccountTransactionService.save(expense);
      expect(source.balance, 380);

      final expenseSnap = AccountTransactionService.snapshot(expense);
      await AccountTransactionService.delete(expense);
      expect(source.balance, 500);
      expect(HiveService.getBox(), isEmpty);

      await AccountTransactionService.restore(expenseSnap);
      expect(source.balance, 380);
      expect(HiveService.getBox().length, 1);

      final tx = await AccountTransactionService.transfer(
        sourceAccountId: source.id,
        targetAccountId: target.id,
        amount: 80,
        date: DateTime(2026, 11, 20),
        note: 'Chuyển tiết kiệm',
      );
      expect(source.balance, 300);
      expect(target.balance, 180);

      final transferSnap = AccountTransactionService.snapshot(tx);
      await AccountTransactionService.delete(tx);
      expect(source.balance, 380);
      expect(target.balance, 100);

      await AccountTransactionService.restore(transferSnap);
      expect(source.balance, 300);
      expect(target.balance, 180);
      expect(HiveService.getBox().length, 2);
    },
  );
}
