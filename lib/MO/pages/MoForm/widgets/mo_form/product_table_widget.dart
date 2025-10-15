import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../bloc/mo_form/mo_form_bloc.dart';
import '../../bloc/mo_form/mo_form_event.dart';
import '../../models/product.dart';
import '../../models/stock_move.dart';
import 'dialogs/add_product_line_dialog.dart';
import 'dialogs/edit_product_line_dialog.dart';

class ProductTableWidget extends StatelessWidget {
  final List<StockMove> moveProducts;
  final bool isDraft;
  final bool isDone;
  final bool isCancel;
  final List<Product> products;
  final Function(StockMove, int) onProductTapped;
  final Function() onAddProductLine;
  final Function(int, bool) onConsumeUpdated;

  const ProductTableWidget({
    super.key,
    required this.moveProducts,
    required this.isDraft,
    required this.isDone,
    required this.isCancel,
    required this.products,
    required this.onProductTapped,
    required this.onAddProductLine,
    required this.onConsumeUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      "Product",
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      "To Consume",
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (!isDraft) ...[
                    Expanded(
                      flex: 2,
                      child: Text(
                        "Quantity",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        "Consumed",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(),
          ...moveProducts.asMap().entries.map((entry) {
            int index = entry.key;
            StockMove product = entry.value;
            return GestureDetector(
              onTap: () {
                if (!isDone) {
                  onProductTapped(product, index);
                  final moFormBloc = context.read<MoFormBloc>();
                  print("sdfgggggggggggggggg");

                  showDialog(
                    context: context,
                    builder: (context) => EditProductLineDialog(
                      product: product,
                      index: index,
                      products: products,
                      isDraft: isDraft,
                      onSave: (productId, productName, quantity, toConsume) {
                        moFormBloc.add(
                          UpdateProductMove(
                            productMoveId: product.id,
                            productId: productId,
                            productName: productName,
                            quantity: quantity,
                            toConsume: toConsume,
                          ),
                        );
                      },
                      onDelete: () {
                        moFormBloc.add(DeleteProductMove(product.id));
                      },
                    ),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        product.productId?[1]?.toString() ?? '',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        product.toConsume.toString(),
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (!isDraft) ...[
                      Expanded(
                        flex: 2,
                        child: Text(
                          product.quantity.toString(),
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Switch(
                          value: product.picked == true,
                          onChanged: (bool value) {
                            if (!isDone) {
                              onConsumeUpdated(product.id, value);
                            }
                          },
                          activeColor: isDark ? Colors.white : Colors.green,
                          inactiveThumbColor: isDark ? Colors.grey : Colors.red,
                          inactiveTrackColor: isDark
                              ? Colors.grey.withOpacity(0.5)
                              : Colors.red.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          if (!isDone && !isCancel)
            GestureDetector(
              onTap: () {
                onAddProductLine();

                final moFormBloc = context.read<MoFormBloc>();

                showDialog(
                  context: context,
                  builder: (context) => AddProductLineDialog(
                    products: products,
                    isDraft: isDraft,
                    onAdd: (productId, productName, toConsume, quantity) {
                      final moId = int.parse(
                        moFormBloc.state.moItem[0]['id'].toString(),
                      );
                      moFormBloc.add(
                        AddProductToLine(
                          moId: moId,
                          productId: productId,
                          productName: productName,
                          toConsume: toConsume,
                          quantity: quantity,
                          moProductId:
                              moFormBloc.state.moItem[0]['product_id'][0],
                        ),
                      );
                    },
                  ),
                );
              },
              child: Text(
                "+ Add a line",
                style: GoogleFonts.inter(
                  color: isDark? Colors.white: Color(0xFFC03355),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
