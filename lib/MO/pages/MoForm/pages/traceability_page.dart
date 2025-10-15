import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import '../bloc/traceability/traceability_bloc.dart';
import '../bloc/traceability/traceability_event.dart';
import '../bloc/traceability/traceability_state.dart';
import '../models/stock_move.dart';

class TraceabilityPage extends StatelessWidget {
  final List<dynamic> moItem;
  final List<StockMove> moveProducts;

  const TraceabilityPage({
    super.key,
    required this.moItem,
    required this.moveProducts,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocProvider(
      create: (_) =>
          TraceabilityBloc(moItem: moItem, moveProducts: moveProducts)
            ..add(LoadTraceabilityEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Traceability Report',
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
          child: BlocBuilder<TraceabilityBloc, TraceabilityState>(
            builder: (context, state) {
              if (state is TraceabilityLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is TraceabilityError) {
                return Center(child: Text('Error: ${state.message}'));
              } else if (state is TraceabilityLoaded) {
                return TraceabilityDataTable(
                  moItem: moItem,
                  moveProducts: moveProducts,
                  productDetails: state.productDetails,
                  moveLines: state.moveLines,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

class TraceabilityDataTable extends StatefulWidget {
  final List<dynamic> moItem;
  final List<StockMove> moveProducts;
  final List<dynamic> productDetails;
  final List<dynamic> moveLines;

  const TraceabilityDataTable({
    super.key,
    required this.moItem,
    required this.moveProducts,
    required this.productDetails,
    required this.moveLines,
  });

  @override
  State<TraceabilityDataTable> createState() => _TraceabilityDataTableState();
}

class _TraceabilityDataTableState extends State<TraceabilityDataTable> {
  late List<bool> isExpanded;

  @override
  void initState() {
    super.initState();
    isExpanded = List.filled(widget.moveProducts.length, false);
  }

  @override
  Widget build(BuildContext context) {
    List<DataRow> dataRows = [];
    final rawDate = widget.moItem[0]['date_finished'];
    DateTime parsedDate = DateTime.parse(
      "${rawDate}Z",
    ).toLocal();
    String formattedDate = DateFormat(
      'MM/dd/yyyy HH:mm:ss',
    ).format(parsedDate);

    dataRows.add(
      DataRow(
        cells: [
          DataCell(
            Text(
              widget.moItem[0]['name'] ?? '-',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
          DataCell(
            Text(
              widget.productDetails.isNotEmpty
                  ? widget.productDetails[0]['name'] ?? '-'
                  : '-',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
          DataCell(
            Text(
              formattedDate ?? '-',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
          DataCell(
            Text(
              (widget.moItem[0]['lot_producing_id'] is List &&
                      widget.moItem[0]['lot_producing_id']!.length > 1)
                  ? widget.moItem[0]['lot_producing_id'][1].toString()
                  : '-',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
          DataCell(
            Text('Production', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
          ),
          DataCell(
            Text(
              widget.moItem[0]['location_dest_id'] is List
                  ? (widget.moItem[0]['location_dest_id'][1] ?? '-')
                  : '-',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
          DataCell(
            Text(
              widget.moItem[0]['product_qty'].toString(),
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    for (int i = 0; i < widget.moveProducts.length; i++) {
      final move = widget.moveProducts[i];
      final moveLine = widget.moveLines.length > i ? widget.moveLines[i] : null;

      dataRows.add(
        DataRow(
          cells: [
            DataCell(
              IconButton(
                icon: Icon(
                  isExpanded[i]
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                ),
                onPressed: () {
                  setState(() {
                    isExpanded[i] = !isExpanded[i];
                  });
                },
              ),
            ),
            DataCell(Text(move.productId?[1] ?? '-')),
            DataCell(Text(formattedDate ?? '-')),
            DataCell(
              Text(
                moveLine != null && moveLine.isNotEmpty
                    ? (moveLine[0]['lot_id'] is List
                          ? moveLine[0]['lot_id'][1].toString()
                          : moveLine[0]['lot_id'].toString())
                    : '-',
              ),
            ),
            DataCell(Text(move.locationId?[1] ?? '-')),
            DataCell(Text(move.locationDestId?[1] ?? '-')),
            DataCell(Text(move.quantity.toString())),
          ],
        ),
      );

      if (isExpanded[i]) {
        dataRows.add(
          DataRow(
            cells: [
              const DataCell(Text('')),
              DataCell(
                Text(
                  'Inventory Adjustment',
                  style: GoogleFonts.inter(fontStyle: FontStyle.italic),
                ),
              ),
              DataCell(Text(formattedDate ?? '-')),
              DataCell(
                Text(
                  moveLine != null && moveLine.isNotEmpty
                      ? (moveLine[0]['lot_id'] is List
                            ? moveLine[0]['lot_id'][1].toString()
                            : moveLine[0]['lot_id'].toString())
                      : '-',
                ),
              ),
              const DataCell(Text("Inventory adjustment")),
              const DataCell(Text('Stock')),
              DataCell(
                Text(
                  ((move.productVirtualAvailable ?? 0) + (move.quantity ?? 0))
                      .toString(),
                ),
              ),
            ],
          ),
        );
      }
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          DataColumn(
            label: Text(
              'Reference',
              style: GoogleFonts.inter(
                color: Color(0xFFC03355),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              'Product',
              style: GoogleFonts.inter(
                color: Color(0xFFC03355),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              'Date',
              style: GoogleFonts.inter(
                color: Color(0xFFC03355),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              'Lot/Serial #',
              style: GoogleFonts.inter(
                color: Color(0xFFC03355),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              'From',
              style: GoogleFonts.inter(
                color: Color(0xFFC03355),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              'To',
              style: GoogleFonts.inter(
                color: Color(0xFFC03355),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          DataColumn(
            label: Text(
              'Quantity',
              style: GoogleFonts.inter(
                color: Color(0xFFC03355),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        rows: dataRows,
      ),
    );
  }
}
