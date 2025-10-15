import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/product.dart';

class AddProductLineDialog extends StatefulWidget {
  final List<Product> products;
  final bool isDraft;
  final Function(int, String, double, double) onAdd;

  const AddProductLineDialog({
    super.key,
    required this.products,
    required this.isDraft,
    required this.onAdd,
  });

  @override
  State<AddProductLineDialog> createState() => _AddProductLineDialogState();
}

class _AddProductLineDialogState extends State<AddProductLineDialog> {
  final TextEditingController qtyToConsumeController = TextEditingController(
    text: '0',
  );
  final TextEditingController qtyController = TextEditingController(text: '0');
  int? selectedMo;
  String? selectedMoName;
  String errorMessage = '';
  bool isLoading = false;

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
              'Add a Product Line',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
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
                      labelText: 'To Consume QTY',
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
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : Colors.black87,
                  side: BorderSide(color: isDark ? Colors.white : Color(0xFFC03355)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                child: Text(
                  "CANCEL",
                  style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Color(0xFFC03355)),
                ),
              ),
            ),
            const SizedBox(width: 10),

            Expanded(
              child: ElevatedButton.icon(
                onPressed: () async {
                  final enteredToConsumeQty =
                      double.tryParse(qtyToConsumeController.text.trim()) ?? 0.0;
                  final enteredQty =
                      double.tryParse(qtyController.text.trim()) ?? 0.0;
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
                  widget.onAdd(
                    selectedMo!,
                    selectedMoName ?? 'Unnamed',
                    enteredToConsumeQty,
                    enteredQty,
                  );
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                  setState(() {
                    isLoading = false;
                  });
                },
                icon: const Icon(Icons.add, color: Colors.white,),
                label: Text(
                  'Add',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC03355),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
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
