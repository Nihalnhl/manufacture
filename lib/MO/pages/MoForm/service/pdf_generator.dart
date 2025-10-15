import 'package:flutter/material.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/service/mo_form_service.dart';

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle, Uint8List;
import 'package:flutter/rendering.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import '../models/mo_work_order.dart';
import '../models/stock_move.dart';

class PdfGenerator {
  final List<dynamic> moItem;
  final List<StockMove> moveProducts;
  final List<MoWorkOrder> workOrders;
  final BuildContext context;

  PdfGenerator({
    required this.moItem,
    required this.workOrders,
    required this.moveProducts,
    required this.context,
  });

  StateInfo getMoStateInfo(String? state) {
    switch ((state ?? '').toLowerCase()) {
      case 'draft':
        return StateInfo('Draft', Colors.blue);
      case 'confirmed':
        return StateInfo('Confirmed', Colors.teal);
      case 'progress':
        return StateInfo('In Progress', Colors.orange);
      case 'to_close':
        return StateInfo('To Close', Colors.green);
      case 'done':
        return StateInfo('Done', Colors.green.shade900);
      case 'cancel':
        return StateInfo('Cancelled', Colors.redAccent);
      default:
        return StateInfo(state?.toUpperCase() ?? 'UNKNOWN', Colors.grey);
    }
  }

  Widget buildMoStatusChip(String? state) {
    final moInfo = getMoStateInfo(state);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: moInfo.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        moInfo.text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  StateInfo getOperationStatusInfo(String? status) {
    switch ((status ?? '').toLowerCase()) {
      case 'pending':
        return StateInfo('Waiting for another WO', Colors.teal);
      case 'waiting':
        return StateInfo('Waiting for Components', Colors.amber);
      case 'ready':
        return StateInfo('Ready', Colors.blue);
      case 'progress':
        return StateInfo('In Progress', Colors.orange);
      case 'done':
        return StateInfo('Finished', Colors.green);
      case 'cancel':
        return StateInfo('Cancelled', Colors.redAccent);
      default:
        return StateInfo((status ?? 'UNKNOWN').toUpperCase(), Colors.grey);
    }
  }

  Widget buildOperationStatusChip(String? status) {
    final info = getOperationStatusInfo(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: info.color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        info.text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> generateAndSavePdf() async {
    try {
      final pdf = pw.Document();

      final regularFont = pw.Font.ttf(
        await rootBundle.load('fonts/NotoSans-Regular.ttf'),
      );
      final boldFont = pw.Font.ttf(
        await rootBundle.load('fonts/NotoSans-Bold.ttf'),
      );

      final baseTextStyle = pw.TextStyle(font: regularFont, fontSize: 12);
      final boldTextStyle = pw.TextStyle(font: boldFont, fontSize: 12);

      final moName = moItem[0]['name'] ?? 'Unnamed MO';
      final moProduct = moItem[0]['product_id']?[1] ?? 'Unnamed Product';
      final moQty = moItem[0]['product_qty'] ?? 0.0;
      final moState = moItem[0]['state'] ?? 'unknown';
      final moInfo = getMoStateInfo(moState);

      final moFinishedDate = moItem[0]['date_finished'] != null
          ? moItem[0]['date_finished'].toString().split(' ')[0]
          : '-';

      double totalMoCost = 0;
      double totalRealCost = 0;

      final odooMoService = MoFormService();
      await odooMoService.initializeClient();
      List<Map<String, dynamic>> materialsData = [];

      for (var product in moveProducts) {
        List<dynamic> productDetails = await odooMoService.loadProductDetails(
          product.productId?[0],
        );

        double unitCost = productDetails[0]['standard_price'] ?? 0.0;
        double moCost =
            (product.availability != null && product.availability! > 0)
            ? product.availability! * unitCost
            : unitCost * (product.toConsume ?? 0.0);
        double realCost = unitCost * (product.toConsume ?? 0.0);

        totalMoCost += moCost;
        totalRealCost += realCost;

        materialsData.add({
          'description': product.productId?[1] ?? 'Unnamed Product',
          'quantity': product.toConsume ?? 0.0,
          'unitCost': unitCost,
          'moCost': moCost,
          'realCost': realCost,
        });
      }

      double totalOperationHours = 0;

      final operationRows = workOrders.map((operation) {
        final durationStr = operation.formattedDuration ?? '0:00';
        final parts = durationStr.split(':');
        final hours = (parts.length == 2)
            ? (double.tryParse(parts[0]) ?? 0.0) +
                  ((double.tryParse(parts[1]) ?? 0.0) / 60)
            : 0.0;

        totalOperationHours += hours;

        return [
          operation.operation ?? 'Unnamed Operation',
          operation.state ?? '-',
          durationStr,
          operation.costs_hour?.toStringAsFixed(2) ?? '0.00',
        ];
      }).toList();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Manufacturing Order Overview',
                style: pw.TextStyle(font: boldFont, fontSize: 20),
              ),
            ),

            pw.SizedBox(height: 10),
            pw.Text("MO Name: $moName", style: baseTextStyle),
            pw.Text("Product: $moProduct", style: baseTextStyle),
            pw.Text("Quantity: $moQty", style: baseTextStyle),
            pw.Text(
              "Status: ${moInfo.text}",
              style: pw.TextStyle(
                font: boldFont,
                fontSize: 12,
                color: toPdfColor(moInfo.color),
              ),
            ),
            pw.Text("Receipt Date: $moFinishedDate", style: baseTextStyle),

            pw.SizedBox(height: 20),

            pw.Text(
              'Materials',
              style: pw.TextStyle(font: boldFont, fontSize: 16),
            ),
            pw.SizedBox(height: 8),
            pw.Table.fromTextArray(
              headers: [
                'Description',
                'Quantity',
                'Unit Cost',
                'MO Cost',
                'Real Cost',
              ],
              data: materialsData.map((item) {
                return [
                  item['description'],
                  item['quantity'].toStringAsFixed(2),
                  item['unitCost'].toStringAsFixed(2),
                  item['moCost'].toStringAsFixed(2),
                  item['realCost'].toStringAsFixed(2),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(
                font: boldFont,
                fontSize: 12,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: PdfColors.blue),
              cellStyle: baseTextStyle,
              border: pw.TableBorder.all(color: PdfColors.grey),
              cellAlignment: pw.Alignment.centerLeft,
            ),

            pw.SizedBox(height: 10),
            pw.Text(
              'Total MO Cost: ${totalMoCost.toStringAsFixed(2)}',
              style: boldTextStyle,
            ),
            pw.Text(
              'Total Real Cost: ${totalRealCost.toStringAsFixed(2)}',
              style: boldTextStyle,
            ),

            pw.SizedBox(height: 20),

            pw.Text(
              'Work Orders',
              style: pw.TextStyle(font: boldFont, fontSize: 16),
            ),
            pw.SizedBox(height: 8),

            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey),
              columnWidths: {
                0: const pw.FlexColumnWidth(3),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: PdfColors.deepPurple),
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Operation',
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 12,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Status',
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 12,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Duration (hh:mm)',
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 12,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(6),
                      child: pw.Text(
                        'Cost/Hour',
                        style: pw.TextStyle(
                          font: boldFont,
                          fontSize: 12,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                ...workOrders.map((operation) {
                  final statusInfo = getOperationStatusInfo(operation.state);

                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          operation.operation ?? 'Unnamed Operation',
                          style: baseTextStyle,
                        ),
                      ),

                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          statusInfo.text,
                          style: pw.TextStyle(
                            font: boldFont,
                            fontSize: 12,
                            color: toPdfColor(statusInfo.color),
                          ),
                        ),
                      ),

                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          operation.formattedDuration ?? '0:00',
                          style: baseTextStyle,
                        ),
                      ),

                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(
                          (operation.costs_hour?.toStringAsFixed(2) ?? '0.00'),
                          style: baseTextStyle,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),

            pw.SizedBox(height: 10),

            pw.Text(
              'Total Operation Hours: ${totalOperationHours.toStringAsFixed(2)}',
              style: boldTextStyle,
            ),
          ],
        ),
      );

      final downloadDir = await _getDownloadDirectory();

      if (downloadDir == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Storage permission denied or unavailable"),
          ),
        );
        return;
      }

      final filePath = p.join(
        downloadDir.path,
        "MO_Overview_${DateTime.now().millisecondsSinceEpoch}.pdf",
      );

      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "PDF saved in Downloads folder",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );
    } catch (e) {
      debugPrint("Error generating PDF: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to generate PDF")));
    }
  }

  Future<bool> _requestStoragePermission() async {
    final statuses = await [Permission.storage, Permission.photos].request();

    return statuses.values.any((status) => status.isGranted);
  }

  Future<Directory?> _getDownloadDirectory() async {
    bool hasPermission = await _requestStoragePermission();

    if (!hasPermission) {
      debugPrint("Storage permission denied.");
      return null;
    }

    if (Platform.isAndroid) {
      return Directory('/storage/emulated/0/Download');
    } else if (Platform.isIOS) {
      return await getApplicationDocumentsDirectory();
    }
    return null;
  }

  Future<void> savePdfFile(Uint8List pdfBytes, BuildContext context) async {
    try {
      final downloadDir = await _getDownloadDirectory();

      if (downloadDir == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Storage permission denied or unavailable"),
          ),
        );
        return;
      }

      final filePath =
          "${downloadDir.path}/MO_Overview_${DateTime.now().millisecondsSinceEpoch}.pdf";

      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("PDF saved to: $filePath")));

      debugPrint("PDF successfully saved to: $filePath");
    } catch (e) {
      debugPrint("Error saving PDF: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to save PDF")));
    }
  }
}

class StateInfo {
  final String text;
  final Color color;

  StateInfo(this.text, this.color);
}

PdfColor toPdfColor(Color color) {
  return PdfColor.fromInt(color.value);
}
