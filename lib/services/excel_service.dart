import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:intl/intl.dart';
import 'package:money_checker/models/expense.dart';
import 'package:share_plus/share_plus.dart';

class ExcelService {
  static Future<void> exportAndShare(List<Expense> expenses) async {
    String cell(int index, String value, {bool number = false}) {
      final ref = '${_column(index)}1';
      final safe = const HtmlEscape().convert(value);
      return number
          ? '<c r="$ref"><v>$safe</v></c>'
          : '<c r="$ref" t="inlineStr"><is><t xml:space="preserve">$safe</t></is></c>';
    }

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
    final rows = <String>[];
    rows.add(
      '<row r="1">${List.generate(headers.length, (i) => cell(i, headers[i])).join()}</row>',
    );
    for (var i = 0; i < expenses.length; i++) {
      final item = expenses[i];
      final row = i + 2;
      final values = [
        DateFormat('dd/MM/yyyy').format(item.date),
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
      rows.add(
        '<row r="$row">${List.generate(values.length, (col) => cell(col, values[col], number: col == 7 || col == 8).replaceAll(RegExp(r'\$[A-Z]+1'), '\$${_column(col)}$row')).join()}</row>',
      );
    }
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
    add(
      'xl/worksheets/sheet1.xml',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>${rows.join()}</sheetData></worksheet>',
    );
    final bytes = ZipEncoder().encode(archive);
    if (bytes == null) throw StateError('Không thể tạo tệp Excel.');
    final filename =
        'money_checker_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    await Share.shareXFiles([
      XFile.fromData(
        Uint8List.fromList(bytes),
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        name: filename,
      ),
    ], text: 'Giao dịch Money Checker');
  }

  static String _column(int index) => String.fromCharCode(65 + index);
}
