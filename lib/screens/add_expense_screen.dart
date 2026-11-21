import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app_routes.dart';
import '../models/account.dart';
import '../models/category_model.dart';
import '../models/expense.dart';
import '../services/account_transaction_service.dart';
import '../services/category_service.dart';
import '../services/currency_service.dart';
import '../services/hive_service.dart';
import '../utils/currency_data.dart';
import '../utils/error_logger.dart';
import '../utils/number_input_helper.dart';
import '../widgets/account/account_picker_sheet.dart';
import '../widgets/account/account_selection_card.dart';
import '../widgets/category/category_grid.dart';
import '../widgets/expense/expense_entry_panel.dart';
import '../widgets/expense/expense_keypad.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  bool isIncome = false;
  String selectedCategory = '';
  String selectedCategoryId = '';
  String amountStr = '0';
  String note = '';
  String? selectedAccountId;
  String? sourceAccountId;
  String? targetAccountId;
  bool isTransfer = false;
  bool _saving = false;
  DateTime selectedDate = DateTime.now();

  final PageController _pageController = PageController();
  late final TextEditingController _noteController;
  bool _showKeypad = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.expense?.note ?? '');
    if (widget.expense != null) {
      final existing = widget.expense!;
      isIncome = existing.isIncome;
      isTransfer = existing.isTransfer;
      final matchedCategory = isTransfer
          ? null
          : CategoryService.find(
              id: existing.categoryId,
              name: existing.category.isNotEmpty
                  ? existing.category
                  : existing.title,
              isIncome: isIncome,
            );
      selectedCategory = matchedCategory?.name ?? existing.title;
      selectedCategoryId = matchedCategory?.id ?? existing.categoryId;
      amountStr = formatEditableAmount(existing.amount);
      selectedDate = existing.date;
      note = existing.note;
      selectedAccountId = existing.accountId.isEmpty
          ? null
          : existing.accountId;
      sourceAccountId = existing.isTransfer ? existing.accountId : null;
      targetAccountId = existing.isTransfer
          ? existing.transferToAccountId
          : null;
      _showKeypad = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isTransfer) {
          _pageController.jumpToPage(2);
        } else if (isIncome) {
          _pageController.jumpToPage(1);
        }
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  String _activeCurrencyCode() {
    final accounts = HiveService.getAccountBox().values;
    final id = isTransfer ? sourceAccountId : selectedAccountId;
    return CurrencyService.effectiveCode(_accountById(accounts, id)?.currencyCode);
  }

  void _normalizeAmountForCurrency(String currencyCode) {
    final parsed = double.tryParse(amountStr) ?? 0;
    if (parsed == 0) {
      amountStr = '0';
      return;
    }
    amountStr = formatEditableAmount(
      CurrencyService.round(parsed, currencyCode),
    );
  }

  Future<void> _pickTransactionAccount() async {
    final account = await showAccountPickerSheet(
      context,
      selectedAccountId: selectedAccountId,
    );
    if (account != null && mounted) {
      setState(() {
        selectedAccountId = account.id;
        _normalizeAmountForCurrency(account.currencyCode);
      });
    }
  }

  Future<void> _pickTransferSource() async {
    final account = await showAccountPickerSheet(
      context,
      selectedAccountId: sourceAccountId,
      excludeAccountId: targetAccountId,
    );
    if (account != null && mounted) {
      setState(() {
        sourceAccountId = account.id;
        _normalizeAmountForCurrency(account.currencyCode);
        _showKeypad = sourceAccountId != null && targetAccountId != null;
      });
    }
  }

  Future<void> _pickTransferTarget() async {
    final account = await showAccountPickerSheet(
      context,
      selectedAccountId: targetAccountId,
      excludeAccountId: sourceAccountId,
    );
    if (account != null && mounted) {
      setState(() {
        targetAccountId = account.id;
        _showKeypad = sourceAccountId != null && targetAccountId != null;
      });
    }
  }

  void _onKeypadPressed(String text) {
    if (text == 'Hôm nay' || text.contains('/')) {
      _pickDate();
      return;
    }
    final maxDecimals = currencyInfo(_activeCurrencyCode()).decimalDigits;
    setState(() {
      amountStr = applyKeypadInput(amountStr, text, maxDecimals: maxDecimals);
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final amount = double.tryParse(amountStr) ?? 0;
    if (amount <= 0 || (!isTransfer && selectedCategory.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn danh mục và nhập số tiền lớn hơn 0!'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final existing = widget.expense;
      if (isTransfer) {
        if (sourceAccountId == null || targetAccountId == null) {
          throw const InsufficientTransferBalanceException(
            'Hãy chọn tài khoản nguồn và tài khoản đích.',
          );
        }
        await AccountTransactionService.transfer(
          sourceAccountId: sourceAccountId!,
          targetAccountId: targetAccountId!,
          amount: amount,
          date: selectedDate,
          note: note,
          existing: existing,
        );
      } else {
        final value = Expense(
          title: selectedCategory,
          amount: amount,
          category: selectedCategory,
          date: selectedDate,
          isIncome: isIncome,
          categoryId: selectedCategoryId,
          note: note.trim(),
          accountId: selectedAccountId ?? '',
        );
        final overdrawn = await AccountTransactionService.save(
          value,
          existing: existing,
        );
        if (overdrawn && mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Chi tiêu đã vượt quá số dư tài khoản'),
                duration: Duration(seconds: 2),
              ),
            );
        }
      }
      if (mounted) Navigator.pop(context);
    } on InsufficientTransferBalanceException catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (error, stackTrace) {
      ErrorLogger.log('AddExpenseScreen.save', error, stackTrace);
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể lưu giao dịch. Vui lòng thử lại.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final parsedAmount = double.tryParse(amountStr) ?? 0;
    final allowDecimal = currencyInfo(_activeCurrencyCode()).decimalDigits > 0;
    final now = DateTime.now();
    final isToday =
        selectedDate.day == now.day &&
        selectedDate.month == now.month &&
        selectedDate.year == now.year;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFD740),
        elevation: 0,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Hủy',
            style: TextStyle(color: Colors.black, fontSize: 16),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Lưu giao dịch',
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.checklist_rtl_outlined, size: 26),
          ),
        ],
        title: Text(
          widget.expense != null ? 'Sửa' : 'Thêm',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildTypeTabBar(),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                FocusScope.of(context).unfocus();
                setState(() {
                  _showKeypad = false;
                  selectedCategory = '';
                  isTransfer = index == 2;
                  if (index == 0) isIncome = false;
                  if (index == 1) isIncome = true;
                });
              },
              children: [
                _buildCategoryList(false),
                _buildCategoryList(true),
                _buildTransferAccounts(),
              ],
            ),
          ),
          if (!isTransfer ||
              (sourceAccountId != null && targetAccountId != null))
            ValueListenableBuilder(
              valueListenable: HiveService.getAccountBox().listenable(),
              builder: (context, _, _) {
                final accounts = HiveService.getAccountBox().values;
                final selected = _accountById(
                  accounts,
                  isTransfer ? sourceAccountId : selectedAccountId,
                );
                return ExpenseEntryPanel(
                  selectedAccount: selected,
                  isTransfer: isTransfer,
                  amountStr: amountStr,
                  parsedAmount: parsedAmount,
                  noteController: _noteController,
                  onPickAccount: isTransfer
                      ? _pickTransferSource
                      : _pickTransactionAccount,
                  onClearAccount: () => setState(() {
                    if (isTransfer) {
                      sourceAccountId = null;
                      _showKeypad = false;
                    } else {
                      selectedAccountId = null;
                    }
                  }),
                  onNoteChanged: (value) => note = value,
                  onNoteTap: () => setState(() => _showKeypad = false),
                );
              },
            ),
          if (_showKeypad)
            ExpenseKeypad(
              dateLabel: isToday
                  ? 'Hôm nay'
                  : '${selectedDate.day}/${selectedDate.month}',
              allowDecimal: allowDecimal,
              onKeyPressed: _onKeypadPressed,
              onDone: _save,
            ),
        ],
      ),
    );
  }

  Widget _buildTypeTabBar() => Container(
    color: const Color(0xFFFFD740),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black87),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          _buildTabButton('Chi tiêu', !isIncome && !isTransfer, 0),
          _buildTabButton('Thu nhập', isIncome && !isTransfer, 1),
          _buildTabButton('Chuyển khoản', isTransfer, 2),
          IconButton(
            tooltip: 'Cài đặt danh mục',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.categorySettings,
              arguments: CategorySettingsArgs(isIncome: isIncome),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
    ),
  );

  Widget _buildTabButton(String title, bool isActive, int pageIndex) => Expanded(
    child: GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        _pageController.animateToPage(
          pageIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? const Color(0xFFFFD740) : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ),
  );

  Widget _buildCategoryList(bool income) => ValueListenableBuilder(
    valueListenable: CategoryService.listenable,
    builder: (context, _, _) {
      final categories = CategoryService.ofType(income);
      final currentId = selectedCategoryId.isNotEmpty
          ? selectedCategoryId
          : _categoryIdForName(categories, selectedCategory);
      return CategoryGrid(
        categories: categories,
        selectedCategoryId: currentId,
        onCategorySelected: (category) {
          FocusScope.of(context).unfocus();
          setState(() {
            selectedCategory = category.name;
            selectedCategoryId = category.id;
            _showKeypad = true;
          });
        },
      );
    },
  );

  Widget _buildTransferAccounts() => ValueListenableBuilder(
    valueListenable: HiveService.getAccountBox().listenable(),
    builder: (context, _, _) {
      final accounts = HiveService.getAccountBox().values;
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: AccountSelectionCard(
                  account: _accountById(accounts, sourceAccountId),
                  emptyLabel: 'Lựa chọn',
                  onTap: _pickTransferSource,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Icon(Icons.arrow_forward, size: 32),
              ),
              Expanded(
                child: AccountSelectionCard(
                  account: _accountById(accounts, targetAccountId),
                  emptyLabel: 'Lựa chọn',
                  onTap: _pickTransferTarget,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Account? _accountById(Iterable<Account> accounts, String? id) {
    if (id == null) return null;
    for (final account in accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  String? _categoryIdForName(List<CategoryModel> categories, String name) {
    for (final category in categories) {
      if (category.name == name) return category.id;
    }
    return null;
  }
}
