import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/services/currency_service.dart';
import 'package:money_checker/utils/currency_data.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('currency-service-');
    Hive.init(tempDirectory.path);
    await Hive.openBox<dynamic>('app_settings');
  });

  tearDown(() async {
    await Hive.close();
    await tempDirectory.delete(recursive: true);
  });

  group('CurrencyInfo.decimalDigits & MoneyMath (Phương án 1A)', () {
    test('số chữ số thập phân đúng chuẩn ISO 4217', () {
      expect(currencyInfo('VND').decimalDigits, 0);
      expect(currencyInfo('JPY').decimalDigits, 0);
      expect(currencyInfo('USD').decimalDigits, 2);
      expect(currencyInfo('EUR').decimalDigits, 2);
      expect(currencyInfo('KWD').decimalDigits, 3);
    });

    test('triệt tiêu sai số dấu phẩy động khi cộng/trừ thập phân', () {
      expect(CurrencyService.add(0.1, 0.2, 'USD'), 0.3);
      expect(CurrencyService.subtract(19.99, 0.09, 'USD'), 19.9);
      expect(CurrencyService.round(12.345, 'USD'), 12.35);
      expect(CurrencyService.round(12.345, 'KWD'), 12.345);
      expect(CurrencyService.round(1500.6, 'VND'), 1501.0);
    });
  });

  group('Tiền tệ chính & quy đổi tỷ giá (Phương án 2A)', () {
    test('mặc định tiền tệ chính là VND và cho phép đổi', () async {
      expect(CurrencyService.primaryCurrency, 'VND');
      await CurrencyService.setPrimaryCurrency('USD');
      expect(CurrencyService.primaryCurrency, 'USD');
    });

    test('quy đổi EUR > USD đúng chiều và làm tròn theo decimalDigits đích', () {
      final usdFromEur = CurrencyService.convert(10, from: 'EUR', to: 'USD');
      expect(usdFromEur, greaterThan(10));
      expect(usdFromEur, 10.8);

      // Quy đổi VND -> USD giữ phần cent (2 chữ số thập phân), không bị round thành 0
      final usdFromVnd = CurrencyService.convert(10000, from: 'VND', to: 'USD');
      expect(usdFromVnd, 0.39);
    });

    test('tỷ giá tùy chỉnh của người dùng ghi đè tỷ giá tham khảo mặc định', () async {
      // Đặt 1 USD = 25.000 VND
      await CurrencyService.setCustomRateToPrimary('USD', 25000);
      expect(CurrencyService.hasCustomRate('USD'), isTrue);
      expect(CurrencyService.convert(2, from: 'USD', to: 'VND'), 50000);

      await CurrencyService.removeCustomRate('USD');
      expect(CurrencyService.hasCustomRate('USD'), isFalse);
    });

    test('định dạng tiền tệ theo đúng ký hiệu, không hardcode đ', () {
      expect(CurrencyService.format(1500000, currencyCode: 'VND'), '1.500.000 ₫');
      expect(CurrencyService.format(12.5, currencyCode: 'USD'), '12,5 \$');
      expect(CurrencyService.format(12.345, currencyCode: 'KWD'), '12,345 KWD');
      expect(CurrencyService.formatCompact(-2500000, currencyCode: 'VND'), '-2,50 tr ₫');
    });
  });
}
