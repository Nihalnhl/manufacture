import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

class UnbuildPage extends StatelessWidget {
  final List<dynamic> unbuildOrders;

  const UnbuildPage({super.key, required this.unbuildOrders});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Unbuild Orders',
          style: GoogleFonts.inter(
            // letterSpacing: 0.5,
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(
            HugeIcons.strokeRoundedArrowLeft01,
            color: isDark ? Colors.white : Colors.black,
            size: 28,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        automaticallyImplyLeading: false,
        // backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(
                      label: Text(
                        'Reference',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Product',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Bill of Material',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Manufacturing Order',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Lot/Serial Number',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Quantity',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Company',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Status',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  rows: unbuildOrders.map((item) {
                    print("ssssssssssssssssss$item");
                    return DataRow(
                      cells: [
                        DataCell(Text(item['name']?.toString() ?? 'N/A')),
                        DataCell(
                          Text(
                            item['product_id'] is List
                                ? (item['product_id'][1]?.toString() ?? 'N/A')
                                : 'N/A',
                          ),
                        ),
                        DataCell(
                          Text(
                            item['bom_id'] is List
                                ? (item['bom_id'][1]?.toString() ?? 'N/A')
                                : 'N/A',
                          ),
                        ),
                        DataCell(
                          Text(
                            item['mo_id'] is List
                                ? (item['mo_id'][1]?.toString() ?? 'N/A')
                                : 'N/A',
                          ),
                        ),
                        DataCell(
                          Text(
                            item['lot_id'] is List
                                ? (item['lot_id'][1]?.toString() ?? 'N/A')
                                : 'N/A',
                          ),
                        ),
                        DataCell(
                          Text(item['product_qty']?.toString() ?? 'N/A'),
                        ),
                        DataCell(
                          Text(
                            item['company_id'] is List
                                ? (item['company_id'][1]?.toString() ?? 'N/A')
                                : 'N/A',
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (item['state'] == 'done')
                                  ? Colors.green.withOpacity(0.2)
                                  : (item['state'] == 'draft')
                                  ? Colors.orange.withOpacity(0.2)
                                  : Colors.grey.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              (item['state'] == 'done')
                                  ? 'Done'
                                  : (item['state'] == 'draft')
                                  ? 'Draft'
                                  : item['state']?.toString() ?? 'N/A',
                              style: GoogleFonts.inter(
                                color: (item['state'] == 'done')
                                    ? Colors.green
                                    : (item['state'] == 'draft')
                                    ? Colors.orange
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
