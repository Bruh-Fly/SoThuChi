import 'package:flutter/material.dart';

import '../services/currency_service.dart';
import '../services/onboarding_service.dart';
import '../theme/app_colors.dart';
import '../utils/currency_data.dart';

/// Cổng hiển thị Onboarding lần đầu cài đặt (bỏ qua tự động nếu đã có dữ liệu).
class OnboardingGate extends StatefulWidget {
  final Widget child;
  const OnboardingGate({super.key, required this.child});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  late bool _showOnboarding = OnboardingService.shouldShow;

  Future<void> _finish() async {
    await OnboardingService.complete();
    if (mounted) setState(() => _showOnboarding = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding) {
      return OnboardingScreen(onFinished: _finish);
    }
    return widget.child;
  }
}

/// 3 màn giới thiệu nhanh + chọn tiền tệ chính ban đầu (E-03).
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinished;
  const OnboardingScreen({super.key, required this.onFinished});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _quickCurrencies = ['VND', 'USD', 'EUR', 'JPY', 'KRW', 'GBP'];

  final PageController _pageController = PageController();
  int _page = 0;
  String _selectedCurrency = CurrencyService.primaryCurrency;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _selectCurrency(String code) async {
    setState(() => _selectedCurrency = code);
    await CurrencyService.setPrimaryCurrency(code);
  }

  void _next() {
    if (_page < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.onFinished,
                child: const Text('Bỏ qua'),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _page = index),
                children: [
                  _IntroSlide(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Quản lý thu chi đơn giản',
                    description:
                        'Ghi nhanh mọi khoản thu, chi và chuyển khoản trong vài giây. '
                        'Dữ liệu lưu hoàn toàn trên thiết bị và hỗ trợ sao lưu JSON bất cứ lúc nào.',
                  ),
                  _CurrencySlide(
                    codes: _quickCurrencies,
                    selectedCode: _selectedCurrency,
                    onSelected: _selectCurrency,
                  ),
                  _IntroSlide(
                    icon: Icons.pie_chart_outline,
                    title: 'Kiểm soát ngân sách rõ ràng',
                    description:
                        'Đặt hạn mức chi tiêu theo tháng và danh mục, theo dõi biểu đồ trực quan '
                        'và cảnh báo kịp thời khi sắp vượt ngân sách.',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final active = i == _page;
                      return Container(
                        width: active ? 24 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: active
                              ? colors.brandYellow
                              : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _next,
                      child: Text(_page == 2 ? 'Bắt đầu ngay' : 'Tiếp tục'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroSlide extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _IntroSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 48,
            backgroundColor: colors.brandYellow.withValues(alpha: 0.2),
            child: Icon(icon, size: 48, color: scheme.onSurface),
          ),
          const SizedBox(height: 28),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencySlide extends StatelessWidget {
  final List<String> codes;
  final String selectedCode;
  final ValueChanged<String> onSelected;

  const _CurrencySlide({
    required this.codes,
    required this.selectedCode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const SizedBox(height: 12),
          CircleAvatar(
            radius: 40,
            backgroundColor: colors.brandYellow.withValues(alpha: 0.2),
            child: Icon(
              Icons.currency_exchange,
              size: 40,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Chọn tiền tệ chính',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Dùng để tổng hợp báo cáo và ngân sách. Bạn có thể đổi lại bất kỳ lúc nào trong Cài đặt.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: codes.map((code) {
              final info = currencyInfo(code);
              final selected = code == selectedCode;
              return ChoiceChip(
                label: Text('$code (${info.symbol})'),
                selected: selected,
                onSelected: (_) => onSelected(code),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
