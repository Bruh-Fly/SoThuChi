import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:money_checker/l10n/app_localizations.dart';
import 'package:money_checker/services/locale_service.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('locale-service-test-');
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>('app_settings');
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('LocaleService mặc định vi, lưu và khôi phục en / system / vi', () async {
    expect(LocaleService.languageCode, LocaleService.codeVi);
    expect(LocaleService.locale, const Locale('vi'));

    await LocaleService.setLanguageCode(LocaleService.codeEn);
    expect(LocaleService.languageCode, LocaleService.codeEn);
    expect(LocaleService.locale, const Locale('en'));

    await LocaleService.setLanguageCode(LocaleService.codeSystem);
    expect(LocaleService.languageCode, LocaleService.codeSystem);
    expect(LocaleService.locale, isNull);
  });

  testWidgets('AppLocalizations nạp đúng chuỗi tiếng Việt và tiếng Anh', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (ctx) => Text(AppLocalizations.of(ctx)!.navHome),
        ),
      ),
    );
    expect(find.text('Home'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Builder(
          builder: (ctx) => Text(AppLocalizations.of(ctx)!.navHome),
        ),
      ),
    );
    expect(find.text('Trang chủ'), findsOneWidget);
  });
}
