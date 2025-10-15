import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/mo_work_order.dart';
import '../models/stock_move.dart';
import '../service/mo_form_service.dart';
import 'package:intl/intl.dart';
import 'status_chip.dart';

Future<Widget> buildHeaderCard(
  bool isDark,
  List<dynamic> moItem,
  List<StockMove> moveProducts,
  List<MoWorkOrder> workOrders,
) async {
  final odooMoService = MoFormService();
  await odooMoService.initializeClient();

  List<dynamic> productDetails = await odooMoService.loadProductDetails(
    moItem[0]['product_id'][0],
  );

  double totalMoCost = 0;
  double totalRealCost = 0;

  for (var product in moveProducts) {
    List<dynamic> productDetails = await odooMoService.loadProductDetails(
      product.productId?[0],
    );
    double unitCost = productDetails[0]['standard_price'] ?? 0.0;
    double moCost = (product.availability != null && product.availability! > 0)
        ? product.availability! * unitCost
        : unitCost * (product.toConsume ?? 0.0);
    double realCost = unitCost * (product.toConsume ?? 0.0);

    totalMoCost += moCost;
    totalRealCost += realCost;
  }

  String formattedDate;
  if (moItem[0]['date_finished'] != null) {
    final rawDateFinished = moItem[0]['date_finished'];
    DateTime parsedDateFinished = DateTime.parse(
      "${rawDateFinished}Z",
    ).toLocal();
    formattedDate = DateFormat('MM/dd/yyyy').format(parsedDateFinished);
  } else {
    formattedDate = '-';
  }

  return Card(
    elevation: 6,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    shadowColor: Colors.grey.shade300,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            moItem[0]['name'] ?? 'Item Name',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.grey.shade400, thickness: 1.2),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                moItem[0]['product_id'][1] ?? '',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              buildStatusMrp(moItem[0]['state']),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    children: [
                      TextSpan(
                        text: 'Quantity: ',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: '${moItem[0]['product_qty'] ?? 0}',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    children: [
                      TextSpan(
                        text: 'Unit Cost: ',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text:
                            '${productDetails[0]['standard_price']?.toStringAsFixed(2) ?? 0.0}',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    children: [
                      TextSpan(
                        text: 'MO Cost: ',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: totalMoCost.toStringAsFixed(2),
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    children: [
                      TextSpan(
                        text: 'Real Cost: ',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: totalRealCost.toStringAsFixed(2),
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          RichText(
            text: TextSpan(
              style: GoogleFonts.inter(
                fontSize: 16,
                color: isDark ? Colors.white : Colors.black87,
              ),
              children: [
                TextSpan(
                  text: 'Receipt: ',
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: "Expected ${formattedDate}",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Future<Widget> buildMaterialTable(
  bool isDark,
  List<StockMove> moveProducts,
  List<MoWorkOrder> workOrders,
) async {
  print("345678moveProducts$workOrders");
  final odooMoService = MoFormService();
  await odooMoService.initializeClient();

  List<Map<String, dynamic>> materialsData = [];
  double totalMoCost = 0;
  double totalRealCost = 0;
  double totalOperationQuantity = 0;

  for (var product in moveProducts) {
    print("moveProducts$moveProducts");
    print(product.productId?[0]);
    List<dynamic> productDetails = await odooMoService.loadProductDetails(
      product.productId?[0],
    );
    print("productDetailsssssssswyugfuy$productDetails");

    double unitCost = productDetails[0]['standard_price'] ?? 0.0;
    double moCost = (product.availability != null && product.availability! > 0)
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
  for (var operation in workOrders) {
    final opQuantityStr = operation.formattedDuration ?? '0:00';
    final parts = opQuantityStr.split(':');

    if (parts.length == 2) {
      final hours = double.tryParse(parts[0]) ?? 0.0;
      final minutes = double.tryParse(parts[1]) ?? 0.0;

      totalOperationQuantity += hours + (minutes / 60);
    }
  }
  print("materialsDatasssssssss$materialsData");
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Table(
        border: TableBorder.all(
          color: isDark ? Colors.white : Color(0xFFC03355),
        ),
        columnWidths: const {
          0: FixedColumnWidth(200),
          1: FixedColumnWidth(180),
          2: FixedColumnWidth(100),
          3: FixedColumnWidth(100),
          4: FixedColumnWidth(100),
          5: FixedColumnWidth(100),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          if (materialsData.isNotEmpty)
            TableRow(
              decoration: BoxDecoration(
                color: isDark
                    ? Color(0xFF2A2A2A)
                    : Color(0xFFC03355).withOpacity(0.3),
              ),
              children: [
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Description',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Status',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Quantity',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Unit Cost',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'MO Cost',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Real Cost',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ...materialsData.map(
            (data) => TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    data['description'],
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    data['quantity'].toStringAsFixed(2),
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    data['unitCost'].toStringAsFixed(2),
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    data['moCost'].toStringAsFixed(2),
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    data['realCost'].toStringAsFixed(2),
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (workOrders.isNotEmpty)
            TableRow(
              decoration: BoxDecoration(
                color: isDark
                    ? Color(0xFF2A2A2A)
                    : Color(0xFFC03355).withOpacity(0.3),
              ),
              children: [
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Operations',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                Padding(padding: EdgeInsets.all(8.0), child: Text('')),
                Padding(padding: EdgeInsets.all(8.0), child: Text('')),
              ],
            ),
          ...workOrders.map(
            (operation) => TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    operation.operation ?? 'Unnamed Operation',
                    style: GoogleFonts.inter(color: Colors.black),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: buildStatusChip(operation.state),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    operation.formattedDuration ?? '0.00',
                    style: GoogleFonts.inter(color: Colors.black),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    operation.costs_hour?.toStringAsFixed(2) ?? '0.00',
                    style: GoogleFonts.inter(color: Colors.black),
                  ),
                ),
                const Padding(padding: EdgeInsets.all(8.0), child: Text('-')),
                const Padding(padding: EdgeInsets.all(8.0), child: Text('-')),
              ],
            ),
          ),
          TableRow(
            decoration: BoxDecoration(
              color: isDark
                  ? Color(0xFF2A2A2A)
                  : Color(0xFFC03355).withOpacity(0.3),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Total',
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
              ),
              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  totalOperationQuantity.toStringAsFixed(2),
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
              ),
              const Padding(padding: EdgeInsets.all(8.0), child: Text('')),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  totalMoCost.toStringAsFixed(2),
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  totalRealCost.toStringAsFixed(2),
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
