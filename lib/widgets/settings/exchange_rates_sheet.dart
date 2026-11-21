import 'package:flutter/material.dart';

import '../../services/currency_service.dart';
import '../../services/hive_service.dart';
import '../../utils/currency_data.dart';
import '../../utils/number_input_helper.dart';

/// Bottom sheet chỉnh tay tỷ giá tham khảo quy đổi sang tiền tệ chính hiện tại.
Future<void> showExchangeRatesSheet(
  BuildContext context, {
  required ValueChanged<String> onMessage,
}) async {
  final primary = CurrencyService.primaryCurrency;
  final accountCodes = HiveService.getAccountBox().values
      .map((a) => a.currencyCode.toUpperCase())
      .toSet();
  final codes = <String>{
    ...accountCodes,
    'USD',
    'EUR',
    'GBP',
    'VND',
    'JPY',
    'KRW',
    'SGD',
    'THB',
    'AUD',
    'CNY',
  }..remove(primary);
  final sortedCodes = codes.toList()..sort();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetCtx) => StatefulBuilder(
      builder: (sheetCtx, setSheetState) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetCtx).height * .72,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  children: [
                    Text(
                      'Tỷ giá tham khảo → $primary',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Chạm vào từng loại tiền để nhập tỷ giá thực tế của bạn.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: sortedCodes.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final code = sortedCodes[index];
                    final info = currencyInfo(code);
                    final rate = CurrencyService.exchangeRate(
                      from: code,
                      to: primary,
                    );
                    final isCustom = CurrencyService.hasCustomRate(code);
                    return ListTile(
                      title: Text('$code (${info.symbol}) · ${info.name}'),
                      subtitle: Text(
                        '1 $code = ${CurrencyService.format(rate, currencyCode: primary)}'
                        '${isCustom ? ' · Tùy chỉnh' : ' · Tham khảo'}',
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _editRate(
                        sheetCtx,
                        code: code,
                        primary: primary,
                        rate: rate,
                        isCustom: isCustom,
                        onUpdated: () => setSheetState(() {}),
                        onMessage: onMessage,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _editRate(
  BuildContext context, {
  required String code,
  required String primary,
  required double rate,
  required bool isCustom,
  required VoidCallback onUpdated,
  required ValueChanged<String> onMessage,
}) async {
  final controller = TextEditingController(
    text: formatEditableAmount(CurrencyService.round(rate, primary)),
  );
  final action = await showDialog<String>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      title: Text('Tỷ giá 1 $code sang $primary'),
      content: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: '1 $code bằng bao nhiêu $primary',
          suffixText: primary,
        ),
      ),
      actions: [
        if (isCustom)
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, 'reset'),
            child: const Text('Mặc định'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx),
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogCtx, 'save'),
          child: const Text('Lưu'),
        ),
      ],
    ),
  );
  final text = controller.text;
  controller.dispose();
  if (action == 'reset') {
    await CurrencyService.removeCustomRate(code);
    onUpdated();
  } else if (action == 'save') {
    final parsed = parseEditableAmount(text);
    if (parsed != null && parsed > 0) {
      await CurrencyService.setCustomRateToPrimary(code, parsed);
      onUpdated();
    } else {
      onMessage('Vui lòng nhập tỷ giá lớn hơn 0.');
    }
  }
}
