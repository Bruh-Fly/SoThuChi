import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:money_checker/models/expense.dart';
import 'package:share_plus/share_plus.dart';

Uint8List _encodeXlsxIsolate(List<List<String>> dataRows) {
  const headers = [
    'Ngày',
    'Loại',
    'Tên giao dịch',
    'Ghi chú',
    'Danh mục',
    'Tài khoản nguồn',
    'Tài khoản đích',
    'Số tiền',
    'Số tiền nhận',
  ];
  const escaper = HtmlEscape();
  String colName(int index) => String.fromCharCode(65 + index);
  String cell(int col, int row, String value, {bool number = false}) {
    final ref = '${colName(col)}$row';
    final safe = escaper.convert(value);
    if (number && safe.isNotEmpty) {
      return '<c r="$ref"><v>$safe</v></c>';
    }
    return '<c r="$ref" t="inlineStr"><is><t xml:space="preserve">$safe</t></is></c>';
  }

  final sheetBuf = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>',
  );
  sheetBuf.write('<row r="1">');
  for (var col = 0; col < headers.length; col++) {
    sheetBuf.write(cell(col, 1, headers[col]));
  }
  sheetBuf.write('</row>');

  for (var i = 0; i < dataRows.length; i++) {
    final rowNum = i + 2;
    final values = dataRows[i];
    sheetBuf.write('<row r="$rowNum">');
    for (var col = 0; col < values.length; col++) {
      sheetBuf.write(
        cell(col, rowNum, values[col], number: col == 7 || col == 8),
      );
    }
    sheetBuf.write('</row>');
  }
  sheetBuf.write('</sheetData></worksheet>');

  final archive = Archive();
  void add(String path, String contents) {
    final data = utf8.encode(contents);
    archive.addFile(ArchiveFile(path, data.length, data));
  }

  add(
    '[Content_Types].xml',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>',
  );
  add(
    '_rels/.rels',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>',
  );
  add(
    'xl/workbook.xml',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Giao dịch" sheetId="1" r:id="rId1"/></sheets></workbook>',
  );
  add(
    'xl/_rels/workbook.xml.rels',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/></Relationships>',
  );
  add('xl/worksheets/sheet1.xml', sheetBuf.toString());

  final bytes = ZipEncoder().encode(archive);
  if (bytes == null) throw StateError('Không thể tạo tệp Excel.');
  return Uint8List.fromList(bytes);
}

class ExcelService {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  /// Tạo bytes `.xlsx` trên background isolate (`compute`) để tránh giật UI khi xuất nhiều dòng (G-04).
  static Future<Uint8List> buildXlsxBytes(List<Expense> expenses) {
    final rows = List<List<String>>.generate(expenses.length, (i) {
      final item = expenses[i];
      return <String>[
        _dateFormat.format(item.date),
        item.isTransfer
            ? 'Chuyển khoản'
            : item.isIncome
            ? 'Thu nhập'
            : 'Chi tiêu',
        item.title,
        item.note,
        item.isTransfer ? 'Chuyển khoản' : item.category,
        item.accountName,
        item.isTransfer ? item.transferToAccountName : '',
        item.amount.toString(),
        item.isTransfer ? item.transferToAmount.toString() : '',
      ];
    }, growable: false);
    return compute(_encodeXlsxIsolate, rows);
  }

  static Future<void> exportAndShare(List<Expense> expenses) async {
    final bytes = await buildXlsxBytes(expenses);
    final filename =
        'money_checker_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    await Share.shareXFiles([
      XFile.fromData(
        bytes,
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        name: filename,
      ),
    ], text: 'Giao dịch Money Checker');
  }
}
