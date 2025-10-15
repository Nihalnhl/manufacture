import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../bloc/product_move/product_move_bloc.dart';
import '../bloc/product_move/product_move_event.dart';
import '../bloc/product_move/product_move_state.dart';
import '../models/stock_move.dart';
import '../widgets/status_product_move_chip.dart';
import 'package:intl/intl.dart';

class ProductMovePage extends StatelessWidget {
  final List<dynamic> moItem;
  final List<StockMove> moveProducts;

  const ProductMovePage({
    super.key,
    required this.moItem,
    required this.moveProducts,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final rawDate = moItem[0]['date_finished'];
    DateTime parsedDate = DateTime.parse(
      "${rawDate}Z",
    ).toLocal();
    String formattedDate = DateFormat(
      'MM/dd/yyyy HH:mm:ss',
    ).format(parsedDate);
    return BlocProvider(
      create: (_) =>
          ProductMoveBloc(moItem: moItem, moveProducts: moveProducts)
            ..add(LoadProductMoveEvent()),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Inventory Moves',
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
        body: BlocBuilder<ProductMoveBloc, ProductMoveState>(
          builder: (context, state) {
            if (state is ProductMoveLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProductMoveError) {
              return Center(child: Text('Error: ${state.message}'));
            } else if (state is ProductMoveLoaded) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(
                      label: Text(
                        'Date',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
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
                        'Lot/Serial Number',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'From',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'To',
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
                        'Status',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  rows: [
                    DataRow(
                      cells: [
                        DataCell(Text(formattedDate ?? '-')),
                        DataCell(Text(moItem[0]['name'] ?? '-')),
                        DataCell(
                          Text(
                            moItem[0]['product_id'] is List
                                ? (moItem[0]['product_id'][1]?.toString() ??
                                      '-')
                                : '-',
                          ),
                        ),
                        DataCell(
                          Text(
                            (moItem[0]['lot_producing_id'] is List &&
                                    moItem[0]['lot_producing_id'].length > 1)
                                ? moItem[0]['lot_producing_id'][1].toString()
                                : '-',
                          ),
                        ),
                        DataCell(
                          Text(
                            moItem[0]['production_location_id'] is List
                                ? (moItem[0]['production_location_id']?[1] ??
                                      '-')
                                : '-',
                          ),
                        ),
                        DataCell(
                          Text(
                            moItem[0]['location_dest_id'] is List
                                ? (moItem[0]['location_dest_id']?[1] ?? '-')
                                : '-',
                          ),
                        ),
                        DataCell(
                          Text(moItem[0]['product_qty']?.toString() ?? '0.00'),
                        ),
                        DataCell(buildMoveStatus(moItem[0]["state"])),
                      ],
                    ),
                    ...List.generate(moveProducts.length, (index) {
                      final move = moveProducts[index];
                      final moveLine = state.moveLines.length > index
                          ? state.moveLines[index]
                          : null;

                      print("moveLine[0]['lot_id']${moveLine[0]['lot_id'] is List}");
                      return DataRow(
                        cells: [
                          DataCell(Text(formattedDate ?? '-')),
                          DataCell(Text(moItem[0]['name'] ?? '-')),
                          DataCell(Text(move.productId?[1] ?? '-')),
                          DataCell(
                            Text(
                              moveLine != null && moveLine.isNotEmpty
                                  ? (moveLine[0]['lot_id'] is List
                                        ? moveLine[0]['lot_id'][1].toString()
                                        : '-')
                                  : '-',
                            ),
                          ),
                          DataCell(Text(move.locationId?[1] ?? '-')),
                          DataCell(Text(move.locationDestId?[1] ?? '-')),
                          DataCell(
                            Text(move.quantity?.toStringAsFixed(2) ?? '0.00'),
                          ),
                          DataCell(buildMoveStatus(moItem[0]["state"])),
                        ],
                      );
                    }),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
