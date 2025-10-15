import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../models/product.dart';

class ScrapProductsDialog extends StatefulWidget {
  final List<Product> productScrap;
  final bool isDraft;
  final Function(int, double, bool) onScrap;

  const ScrapProductsDialog({
    super.key,
    required this.productScrap,
    required this.isDraft,
    required this.onScrap,
  });

  @override
  State<ScrapProductsDialog> createState() => _ScrapProductsDialogState();
}

class _ScrapProductsDialogState extends State<ScrapProductsDialog> {
  int? selectedProductScrap;
  String? selectedProductScrapName;
  double quantity = 1.0;
  bool replenishQty = false;
  String errorMessage = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Scrap Products",
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: Container(
        height: errorMessage.isNotEmpty
            ? MediaQuery.of(context).size.height * 0.25
            : (widget.isDraft
                  ? MediaQuery.of(context).size.height * 0.15
                  : MediaQuery.of(context).size.height * 0.22),
        width: MediaQuery.of(context).size.width * 0.95,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
              items: widget.productScrap.map((p) => p.toJson()).toList(),
              itemAsString: (item) => item?['name'] ?? '',
              selectedItem: widget.productScrap
                  .firstWhere(
                    (element) => element.id == selectedProductScrap,
                    orElse: () => Product(id: 0, name: ''),
                  )
                  .toJson(),
              onChanged: (value) {
                setState(() {
                  selectedProductScrap = value?['id'];
                  selectedProductScrapName = value?['name'];
                });
              },
              dropdownDecoratorProps: DropDownDecoratorProps(
                dropdownSearchDecoration: InputDecoration(
                  labelText: "Select Product",
                  labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500),
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder(),
                ),
              ),
              validator: (value) =>
                  value == null ? 'Please select a product' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: quantity.toString(),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Quantity',
                labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
              onChanged: (value) {
                setState(() {
                  quantity = double.tryParse(value) ?? 1.0;
                });
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: replenishQty,
                  onChanged: (value) {
                    setState(() {
                      replenishQty = value ?? false;
                    });
                  },
                ),
                Text(
                  'Replenish Quantities',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
              ],
            ),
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
      actions: [
        ElevatedButton(
          onPressed: () {
            if (selectedProductScrap == null) {
              setState(() {
                errorMessage = "Please select a product.";
              });
              return;
            }
            widget.onScrap(selectedProductScrap!, quantity, replenishQty);
            Navigator.of(context).pop();
          },
          child: Text(
            "Scrap Products",
            style: GoogleFonts.inter(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFC03355),
          ),
        ),
      ],
    );
  }
}
