import 'dart:typed_data';
import 'dart:html' as html;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/foundation.dart';
import '../models/order.dart';

class PdfService {
  static Future<void> generateAndSaveInvoice(Order order) async {
    try {
      // Create PDF document
      final pdf = pw.Document();

      // Add pages to PDF
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return [
              _buildHeader(order),
              pw.SizedBox(height: 20),
              _buildCustomerInfo(order),
              pw.SizedBox(height: 20),
              _buildOrderItems(order),
              pw.SizedBox(height: 20),
              _buildOrderSummary(order),
              pw.SizedBox(height: 20),
              _buildFooter(),
            ];
          },
        ),
      );

      // Save PDF to device
      await _savePdfToDevice(pdf, order);
    } catch (e) {
      print('Error generating PDF: $e');
      rethrow;
    }
  }

  static pw.Widget _buildHeader(Order order) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'INVOICE',
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blue800,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Order #${order.displayId}',
                  style: const pw.TextStyle(
                    fontSize: 16,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Medusa Store',
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Your Premium E-commerce Store',
                  style: const pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Container(
          width: double.infinity,
          height: 2,
          color: PdfColors.blue800,
        ),
      ],
    );
  }

  static pw.Widget _buildCustomerInfo(Order order) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Bill To:',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
              pw.SizedBox(height: 8),
              if (order.billingAddress != null) ...[
                pw.Text(
                  order.billingAddress!.fullName,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  order.billingAddress!.address1 ?? '',
                  style: const pw.TextStyle(fontSize: 12),
                ),
                if (order.billingAddress!.address2 != null &&
                    order.billingAddress!.address2!.isNotEmpty)
                  pw.Text(
                    order.billingAddress!.address2!,
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                pw.Text(
                  '${order.billingAddress!.city ?? ''}, ${order.billingAddress!.province ?? ''} ${order.billingAddress!.postalCode ?? ''}',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Ship To:',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
              pw.SizedBox(height: 8),
              if (order.shippingAddress != null) ...[
                pw.Text(
                  order.shippingAddress!.fullName,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  order.shippingAddress!.address1 ?? '',
                  style: const pw.TextStyle(fontSize: 12),
                ),
                if (order.shippingAddress!.address2 != null &&
                    order.shippingAddress!.address2!.isNotEmpty)
                  pw.Text(
                    order.shippingAddress!.address2!,
                    style: const pw.TextStyle(fontSize: 12),
                  ),
                pw.Text(
                  '${order.shippingAddress!.city ?? ''}, ${order.shippingAddress!.province ?? ''} ${order.shippingAddress!.postalCode ?? ''}',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Order Details:',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue800,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Order Date: ${_formatDate(order.createdAt)}',
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Status: ${order.statusDisplay}',
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Payment: ${order.paymentStatusDisplay}',
                style: const pw.TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildOrderItems(Order order) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Order Items',
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue800,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(
            color: PdfColors.grey300,
            width: 0.5,
          ),
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(1),
            2: const pw.FlexColumnWidth(1.5),
            3: const pw.FlexColumnWidth(1.5),
          },
          children: [
            // Header
            pw.TableRow(
              decoration: const pw.BoxDecoration(
                color: PdfColors.grey100,
              ),
              children: [
                _buildTableCell('Product', isHeader: true),
                _buildTableCell('Qty', isHeader: true),
                _buildTableCell('Unit Price', isHeader: true),
                _buildTableCell('Total', isHeader: true),
              ],
            ),
            // Items
            ...order.items.map((item) => pw.TableRow(
                  children: [
                    _buildTableCell(item.title),
                    _buildTableCell(item.quantity.toString()),
                    _buildTableCell('\$${item.unitPrice.toStringAsFixed(2)}'),
                    _buildTableCell('\$${item.total.toStringAsFixed(2)}'),
                  ],
                )),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _buildOrderSummary(Order order) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 200,
          child: pw.Column(
            children: [
              _buildSummaryRow(
                  'Subtotal:', '\$${order.subtotal.toStringAsFixed(2)}'),
              _buildSummaryRow(
                  'Tax:', '\$${order.taxTotal.toStringAsFixed(2)}'),
              _buildSummaryRow(
                  'Shipping:', '\$${order.shippingTotal.toStringAsFixed(2)}'),
              if (order.discountTotal > 0)
                _buildSummaryRow('Discount:',
                    '-\$${order.discountTotal.toStringAsFixed(2)}'),
              pw.Container(
                margin: const pw.EdgeInsets.symmetric(vertical: 8),
                height: 1,
                color: PdfColors.grey400,
              ),
              _buildSummaryRow(
                'Total:',
                '\$${order.total.toStringAsFixed(2)}',
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildSummaryRow(String label, String value,
      {bool isTotal = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: isTotal ? 14 : 12,
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: isTotal ? 14 : 12,
              fontWeight: isTotal ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: isTotal ? PdfColors.blue800 : PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Container(
          width: double.infinity,
          height: 1,
          color: PdfColors.grey300,
        ),
        pw.SizedBox(height: 16),
        pw.Text(
          'Thank you for your business!',
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue800,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'For questions about this invoice, contact support@medusastore.com',
          style: const pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey600,
          ),
        ),
      ],
    );
  }

  static Future<void> _savePdfToDevice(pw.Document pdf, Order order) async {
    try {
      final bytes = await pdf.save();
      final fileName =
          'invoice_${order.displayId}_${DateTime.now().millisecondsSinceEpoch}.pdf';

      if (kIsWeb) {
        // For web platform, download the PDF
        final blob = html.Blob([bytes], 'application/pdf');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.document.createElement('a') as html.AnchorElement
          ..href = url
          ..style.display = 'none'
          ..download = fileName;
        html.document.body?.children.add(anchor);
        anchor.click();
        html.document.body?.children.remove(anchor);
        html.Url.revokeObjectUrl(url);

        print('Invoice downloaded: $fileName');
      } else {
        // For mobile platforms, we'll just show the data
        // This is a fallback since we removed platform-specific dependencies
        print('PDF generated but platform-specific save not implemented');
        throw Exception(
            'PDF download not supported on this platform. Please use web version.');
      }
    } catch (e) {
      print('Error saving PDF: $e');
      rethrow;
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
