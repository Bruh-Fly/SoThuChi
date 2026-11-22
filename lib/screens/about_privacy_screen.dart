import 'package:flutter/material.dart';

/// Màn hình Giới thiệu ứng dụng & Chính sách quyền riêng tư (I-04).
class AboutPrivacyScreen extends StatelessWidget {
  const AboutPrivacyScreen({super.key});

  static const String appVersion = '1.0.0+1';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Giới thiệu & Quyền riêng tư')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 28,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sổ thu chi',
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(
                              'Phiên bản $appVersion',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ứng dụng quản lý chi tiêu, thu nhập, ngân sách và ví cá nhân hoạt động hoàn toàn ngoại tuyến (offline-first).',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chính sách quyền riêng tư',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  const _PolicySection(
                    title: '1. Dữ liệu lưu hoàn toàn trên thiết bị',
                    body:
                        'Mọi giao dịch, tài khoản/ví, danh mục, ngân sách và cài đặt của bạn được lưu cục bộ trên thiết bị. '
                        'Ứng dụng không thu thập, không đồng bộ tự động lên máy chủ bên ngoài và không chia sẻ dữ liệu với bên thứ ba.',
                  ),
                  const _PolicySection(
                    title: '2. Không quảng cáo & không theo dõi',
                    body:
                        'Ứng dụng không tích hợp SDK quảng cáo và không theo dõi hành vi người dùng.',
                  ),
                  const _PolicySection(
                    title: '3. Khóa PIN & Sinh trắc học',
                    body:
                        'Mã PIN được lưu dưới dạng mã băm SHA-256 kèm salt ngẫu nhiên trên thiết bị. '
                        'Xác thực vân tay / Face ID do hệ điều hành Android/iOS xử lý trực tiếp; ứng dụng không truy cập hay lưu trữ dữ liệu sinh trắc học.',
                  ),
                  const _PolicySection(
                    title: '4. Sao lưu & Xuất dữ liệu',
                    body:
                        'Tệp sao lưu JSON và báo cáo Excel chỉ được tạo và chia sẻ khi bạn chủ động thao tác. '
                        'Bạn hoàn toàn kiểm soát nơi lưu trữ các tệp này.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;
  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
