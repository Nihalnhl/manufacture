import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/product.dart';
import '../../../models/stock_move.dart';

class EditProductLineDialog extends StatefulWidget {
  final StockMove product;
  final int index;
  final List<Product> products;
  final bool isDraft;
  final Function(int, String, double, double) onSave;
  final Function() onDelete;

  const EditProductLineDialog({
    super.key,
    required this.product,
    required this.index,
    required this.products,
    required this.isDraft,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<EditProductLineDialog> createState() => _EditProductLineDialogState();
}

class _EditProductLineDialogState extends State<EditProductLineDialog> {
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController qtyToConsumeController = TextEditingController();
  int? selectedMo;
  String? selectedMoName;
  String errorMessage = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    qtyController.text = widget.product.quantity.toString();
    qtyToConsumeController.text = widget.product.toConsume.toString();
    selectedMo = widget.product.productId?[0];
    selectedMoName = widget.product.productId?[1];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Edit Product Line',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: isDark ? Colors.white : Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: Container(
        height: errorMessage.isNotEmpty
            ? MediaQuery.of(context).size.height * 0.25
            : (widget.isDraft
                  ? MediaQuery.of(context).size.height * 0.17
                  : MediaQuery.of(context).size.height * 0.24),
        width: MediaQuery.of(context).size.width * 0.95,
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 10,),
                  DropdownSearch<Map<String, dynamic>>(
                    popupProps: PopupProps.menu(
                      showSearchBox: true,
                      searchFieldProps: TextFieldProps(
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          labelText: "Search Product",
                          labelStyle: GoogleFonts.inter(
                            fontWeight: FontWeight.w500,
                          ),
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    items: widget.products.map((p) => p.toJson()).toList(),
                    itemAsString: (item) => item?['name'] ?? '',
                    selectedItem: widget.products
                        .firstWhere(
                          (element) => element.id == selectedMo,
                          orElse: () => Product(id: 0, name: ''),
                        )
                        .toJson(),
                    onChanged: (value) {
                      setState(() {
                        selectedMo = value?['id'];
                        selectedMoName = value?['name'];
                      });
                    },
                    dropdownDecoratorProps: DropDownDecoratorProps(
                      dropdownSearchDecoration: InputDecoration(
                        labelText: "Select Product",
                        labelStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.inventory_2),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    validator: (value) =>
                        value == null ? 'Please select a product' : null,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: qtyToConsumeController,
                    decoration: InputDecoration(
                      labelText: 'To Consume Quantity',
                      labelStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.w500,
                      ),
                      prefixIcon: Icon(Icons.format_list_numbered),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  if (!widget.isDraft) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: qtyController,
                      decoration: InputDecoration(
                        labelText: 'Quantity',
                        labelStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: Icon(Icons.format_list_numbered),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (errorMessage.isNotEmpty)
                    Text(
                      errorMessage,
                      style: GoogleFonts.inter(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                ],
              ),
            ),
            if (isLoading)
              Container(
                color: Colors.black26,
                child: const Center(
                  child: CupertinoActivityIndicator(
                    radius: 30,
                    color: Color(0xFF16605D),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () async {
                  final enteredQty =
                      double.tryParse(qtyController.text.trim()) ?? 0.0;
                  final enteredToConsumeQty =
                      double.tryParse(qtyToConsumeController.text.trim()) ?? 0.0;
                  if (selectedMo == null) {
                    setState(() {
                      errorMessage = "Please select a product.";
                    });
                    return;
                  }
                  setState(() {
                    isLoading = true;
                    errorMessage = '';
                  });
                  widget.onSave(
                    selectedMo!,
                    selectedMoName ?? 'Unnamed',
                    enteredQty,
                    enteredToConsumeQty,
                  );
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                  setState(() {
                    isLoading = false;
                  });
                },
                icon: const Icon(Icons.save),
                label: Text('SAVE', style: GoogleFonts.inter(
                  fontWeight: FontWeight.w500,
                ),),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFBB2649),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () async {
                  setState(() {
                    isLoading = true;
                  });
                  widget.onDelete();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                  setState(() {
                    isLoading = false;
                  });
                },
                icon: const Icon(Icons.delete),
                label: Text('Delete', style: GoogleFonts.inter(
                  fontWeight: FontWeight.w500,
                ),),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
