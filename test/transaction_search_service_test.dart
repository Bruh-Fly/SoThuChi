import 'package:flutter_test/flutter_test.dart';
import 'package:money_checker/models/expense.dart';
import 'package:money_checker/services/transaction_search_service.dart';

void main() {
  final items = [
    Expense(
      title: 'Cà phê sáng',
      amount: 45000,
      category: 'Đồ ăn',
      date: DateTime(2026, 4, 10),
      isIncome: false,
      note: 'Quán góc phố',
      accountName: 'Tiền mặt',
    ),
    Expense(
      title: 'Lương tháng 4',
      amount: 15000000,
      category: 'Lương',
      date: DateTime(2026, 4, 5),
      isIncome: true,
      accountName: 'Ngân hàng',
    ),
    Expense(
      title: 'Chuyển khoản',
      amount: 500000,
      category: 'Chuyển khoản',
      date: DateTime(2026, 4, 12),
      isIncome: false,
      transactionType: 'transfer',
      accountName: 'Ngân hàng',
      transferToAccountName: 'Tiền mặt',
    ),
  ];

  test('lọc theo từ khóa (title/note/category) và sắp xếp mới nhất trước', () {
    final res = TransactionSearchService.filter(
      items,
      const SearchFilterCriteria(query: 'góc phố'),
    );
    expect(res.length, 1);
    expect(res.single.title, 'Cà phê sáng');
  });

  test('lọc theo loại thu/chi bỏ qua giao dịch chuyển khoản', () {
    final res = TransactionSearchService.filter(
      items,
      const SearchFilterCriteria(isIncome: false),
    );
    expect(res.length, 1);
    expect(res.single.title, 'Cà phê sáng');
  });

  test('lọc theo tài khoản khớp cả tài khoản đích của chuyển khoản', () {
    final res = TransactionSearchService.filter(
      items,
      const SearchFilterCriteria(account: 'Tiền mặt'),
    );
    expect(res.length, 2);
    expect(res.first.date, DateTime(2026, 4, 12));
  });
}
