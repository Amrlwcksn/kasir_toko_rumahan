import 'dart:io';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file_plus/open_file_plus.dart';
import '../models/transaction.dart';

class PdfService {
  static final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static Future<void> generateTodayReport(
    List<TransactionModel> transactions,
  ) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateStr = DateFormat('dd MMMM yyyy').format(now);

    final todayTransactions = transactions.where((tx) {
      return tx.date.year == now.year &&
          tx.date.month == now.month &&
          tx.date.day == now.day;
    }).toList();

    // Flatten all items into a single list for the Matrix
    final List<Map<String, dynamic>> matrixData = [];
    int totalRevenue = 0;
    int totalItemsSold = 0;

    // Sorting by date ascending to show chronological flow
    todayTransactions.sort((a, b) => a.date.compareTo(b.date));

    for (var tx in todayTransactions) {
      for (var item in tx.items) {
        matrixData.add({
          'time': DateFormat('HH:mm').format(tx.date),
          'invoice': tx.invoiceNumber,
          'name': item.productNameSnapshot,
          'qty': item.qty,
          'price': item.priceSnapshot,
          'subtotal': item.subtotal,
        });
        totalRevenue += item.subtotal;
        totalItemsSold += item.qty;
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Column(
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'LAPORAN PENJUALAN MATRIX',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    pw.Text('Tanggal: $dateStr'),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      'TOTAL OMZET: ${currencyFormatter.format(totalRevenue)}',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    pw.Text('Total Barang Terjual: $totalItemsSold Item'),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Divider(),
            pw.SizedBox(height: 10),
          ],
        ),
        build: (context) => [
          pw.TableHelper.fromTextArray(
            headers: [
              'No',
              'Jam',
              'Invoice',
              'Nama Barang',
              'Qty',
              'Harga Satuan',
              'Subtotal',
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            data: List.generate(matrixData.length, (index) {
              final row = matrixData[index];
              return [
                (index + 1).toString(),
                row['time'],
                row['invoice'],
                row['name'],
                row['qty'].toString(),
                currencyFormatter.format(row['price']),
                currencyFormatter.format(row['subtotal']),
              ];
            }),
            columnWidths: {
              0: const pw.FixedColumnWidth(30),
              1: const pw.FixedColumnWidth(40),
              2: const pw.FixedColumnWidth(100),
              3: const pw.FlexColumnWidth(4),
              4: const pw.FixedColumnWidth(30),
              5: const pw.FixedColumnWidth(80),
              6: const pw.FixedColumnWidth(80),
            },
            cellAlignment: pw.Alignment.centerLeft,
            cellAlignments: {
              4: pw.Alignment.center,
              5: pw.Alignment.centerRight,
              6: pw.Alignment.centerRight,
            },
          ),
        ],
        footer: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 20),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Dicetak pada: ${DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
              ),
              pw.Text(
                'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
              ),
            ],
          ),
        ),
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File(
      "${output.path}/Laporan_Matrix_${DateFormat('yyyyMMdd').format(now)}.pdf",
    );
    await file.writeAsBytes(await pdf.save());
    await OpenFile.open(file.path);
  }
}
