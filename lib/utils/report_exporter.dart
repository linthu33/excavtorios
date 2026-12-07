import 'dart:typed_data';

import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:excel/excel.dart' as xl;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// အစီရင်ခံစာ Export Helper
/// - PDF — မြန်မာစာ (NotoSansMyanmar) ဖောင့်ဖြင့် ဇယားဆွဲပြီး Share
/// - Excel (.xlsx) — Excel package ဖြင့် ဇယားဆွဲပြီး Share
class ReportExporter {
  static String _fmt(DateTime? d) =>
      d == null ? '-' : '${d.day}-${d.month}-${d.year}';

  // ================= PDF =================
  static Future<void> exportPdf({
    required String title,
    required List<String> headers,
    required List<List<String>> rows,
    String? dateRange,
  }) async {
    // မြန်မာစာ ဖောင့် (assets/fonts) — rootBundle မှ ယူမည်
    final fontData =
        await rootBundle.load('assets/fonts/NotoSansMyanmar-Regular.ttf');
    final myanmarFont = pw.Font.ttf(fontData);

    final doc = pw.Document(theme: pw.ThemeData.withFont(base: myanmarFont));

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'ExcaHub — $title',
                style: pw.TextStyle(
                  font: myanmarFont,
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                _fmt(DateTime.now()),
                style: pw.TextStyle(font: myanmarFont, fontSize: 10),
              ),
            ],
          ),
          if (dateRange != null && dateRange.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'ရက်စွဲ - $dateRange',
              style: pw.TextStyle(font: myanmarFont, fontSize: 10),
            ),
          ],
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headers: headers,
            data: rows,
            headerStyle: pw.TextStyle(
              font: myanmarFont,
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: pw.TextStyle(font: myanmarFont, fontSize: 9),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFF5C518),
            ),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.all(5),
            border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          ),
          if (rows.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.all(16),
              child: pw.Text(
                'အချက်အလက် မရှိပါ။',
                style: pw.TextStyle(font: myanmarFont),
              ),
            ),
        ],
      ),
    );

    await Printing.sharePdf(
      bytes: await doc.save(),
      filename:
          '${title.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  // ================= Excel (.xlsx) =================
  static Future<void> exportExcel({
    required String title,
    required List<String> headers,
    required List<List<String>> rows,
    String? dateRange,
  }) async {
    final excel = xl.Excel.createExcel();
    final xl.Sheet sheet = excel['ExcaHub Report'];

    // Title Row
    final titleCell = sheet.cell(xl.CellIndex.indexByColumnRow(
      columnIndex: 0,
      rowIndex: 0,
    ));
    titleCell.value = xl.TextCellValue('ExcaHub — $title');
    titleCell.cellStyle = xl.CellStyle(bold: true);

    if (dateRange != null && dateRange.isNotEmpty) {
      sheet
          .cell(xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1))
          .value = xl.TextCellValue('ရက်စွဲ - $dateRange');
    }

    // Header Row
    final int headerRow = dateRange != null && dateRange.isNotEmpty ? 2 : 1;
    for (int c = 0; c < headers.length; c++) {
      final cell = sheet.cell(
        xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: headerRow),
      );
      cell.value = xl.TextCellValue(headers[c]);
      cell.cellStyle = xl.CellStyle(bold: true);
    }

    // Data Rows
    for (int r = 0; r < rows.length; r++) {
      for (int c = 0; c < rows[r].length && c < headers.length; c++) {
        sheet.cell(
          xl.CellIndex.indexByColumnRow(
            columnIndex: c,
            rowIndex: headerRow + 1 + r,
          ),
        ).value = xl.TextCellValue(rows[r][c]);
      }
    }

    if (rows.isEmpty) {
      sheet.cell(
        xl.CellIndex.indexByColumnRow(
          columnIndex: 0,
          rowIndex: headerRow + 1,
        ),
      ).value = xl.TextCellValue('အချက်အလက် မရှိပါ။');
    }

    // Default sheet ("Sheet1") ကို ဖျက်မည်
    try {
      excel.rename('ExcaHub Report', 'Report');
      excel.setDefaultSheet('Report');
      excel.delete('Sheet1');
    } catch (_) {}

    final Uint8List bytes =
        Uint8List.fromList(excel.encode() ?? <int>[]);
    if (bytes.isEmpty) throw Exception('Excel encode failed');

    await Share.shareXFiles(
      [
        XFile.fromData(
          bytes,
          name:
              '${title.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.xlsx',
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ),
      ],
      subject: 'ExcaHub — $title',
    );
  }

  // ================= SnackBar helper =================
  static void showSuccess(BuildContext context, String type) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$type ဖိုင် ပြုလုပ်ပြီးပါပြီ — share လုပ်ရန် ဖွင့်နေပါသည်။'),
        backgroundColor: ExcaColors.income,
      ),
    );
  }
}
