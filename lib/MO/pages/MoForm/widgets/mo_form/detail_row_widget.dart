import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/bom.dart';
import '../../models/product.dart';
import '../../models/user_model.dart';

class DetailRowWidget extends StatelessWidget {
  final String label;
  final String value;
  final bool isEditable;
  final Color? valueColor;
  final bool isEditing;
  final List<Bom> billOfMaterial;
  final List<Product> products;
  final List<UserModel> users;
  final Map<String, dynamic> moItem;

  final ValueChanged<Map<String, dynamic>?>? onProductChanged;
  final ValueChanged<Map<String, dynamic>?>? onBomChanged;
  final ValueChanged<Map<String, dynamic>?>? onUserChanged;
  final ValueChanged<String>? onQtyChanged;
  final ValueChanged<DateTime>? onScheduleDateChanged;
  final ValueChanged<DateTime>? onEndDateChanged;
  final VoidCallback? onEditTapped;

  const DetailRowWidget({
    super.key,
    required this.label,
    required this.value,
    required this.isEditable,
    required this.isEditing,
    required this.billOfMaterial,
    required this.products,
    required this.users,
    required this.moItem,
    this.valueColor,
    this.onProductChanged,
    this.onBomChanged,
    this.onUserChanged,
    this.onQtyChanged,
    this.onScheduleDateChanged,
    this.onEndDateChanged,
    this.onEditTapped,
  });

  // @override
  // Widget build(BuildContext context) {
  //   final isDark = Theme.of(context).brightness == Brightness.dark;
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 6),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         SizedBox(
  //           width: 140,
  //           child: Text(
  //             '$label:',
  //             style: GoogleFonts.inter(fontWeight: FontWeight.bold),
  //           ),
  //         ),
  //         Expanded(
  //           child: isEditing
  //               ? _buildEditableWidget(context)
  //               : GestureDetector(
  //                   onTap: isEditable ? onEditTapped : null,
  //                   child: Text(
  //                     value,
  //                     style: GoogleFonts.inter(
  //                       color: isDark? Colors.white70: valueColor ?? Colors.black87,
  //                     ),
  //                   ),
  //                 ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  //
  // Widget _buildEditableWidget(BuildContext context) {
  //   switch (label) {
  //     case 'Product':
  //       final selectedProductMap =
  //           moItem['product_id'] != null && moItem['product_id'] is List
  //           ? {'id': moItem['product_id'][0], 'name': moItem['product_id'][1]}
  //           : null;
  //
  //       return DropdownSearch<Map<String, dynamic>>(
  //         key: ValueKey('product_${selectedProductMap?['id'] ?? 'null'}'),
  //         popupProps: PopupProps.menu(
  //           showSearchBox: true,
  //           searchFieldProps: TextFieldProps(
  //             decoration: InputDecoration(
  //               labelText: "Search Product",
  //               labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500),
  //               prefixIcon: Icon(Icons.search),
  //               border: OutlineInputBorder(),
  //             ),
  //           ),
  //         ),
  //         items: products.map((p) => p.toJson()).toList(),
  //         itemAsString: (item) => item?['name'] ?? '',
  //         selectedItem: selectedProductMap,
  //         onChanged: onProductChanged,
  //         dropdownDecoratorProps: DropDownDecoratorProps(
  //           dropdownSearchDecoration: InputDecoration(
  //             labelText: "Select Product",
  //             labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500),
  //             prefixIcon: Icon(Icons.inventory_2),
  //             border: OutlineInputBorder(),
  //             focusedBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(
  //                 color: Color(0xFFC03355),
  //                 width: 2,
  //               ),
  //             ),
  //             enabledBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(
  //                 color: Colors.grey,
  //                 width: 1.5,
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //
  //     case 'Bill of Material':
  //       final selectedBomMap =
  //           moItem['bom_id'] != null && moItem['bom_id'] is List
  //           ? {'id': moItem['bom_id'][0], 'name': moItem['bom_id'][1]}
  //           : null;
  //
  //       return DropdownSearch<Map<String, dynamic>>(
  //         key: ValueKey('bom_${selectedBomMap?['id'] ?? 'null'}'),
  //         popupProps: PopupProps.menu(
  //           showSearchBox: true,
  //           searchFieldProps: TextFieldProps(
  //             decoration: InputDecoration(
  //               labelText: "Search Bill of Material",
  //               labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500),
  //               prefixIcon: Icon(Icons.search),
  //               border: OutlineInputBorder(),
  //             ),
  //           ),
  //         ),
  //         items: billOfMaterial.map((p) => p.toJson()).toList(),
  //         itemAsString: (item) => item?['name'] ?? '',
  //         selectedItem: selectedBomMap,
  //         onChanged: onBomChanged,
  //         dropdownDecoratorProps: DropDownDecoratorProps(
  //           dropdownSearchDecoration: InputDecoration(
  //             labelText: "Select Bill of Material",
  //             labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500),
  //             prefixIcon: Icon(Icons.factory),
  //             border: OutlineInputBorder(),
  //             focusedBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(
  //                 color: Color(0xFFC03355),
  //                 width: 2,
  //               ),
  //             ),
  //             enabledBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(
  //                 color: Colors.grey,
  //                 width: 1.5,
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //
  //     case 'Quantity':
  //       return Row(
  //         children: [
  //           SizedBox(
  //             width: 80,
  //             child: TextFormField(
  //               autofocus: true,
  //               keyboardType: TextInputType.number,
  //               initialValue: moItem['qty_produced']?.toString() ?? '0',
  //               style: GoogleFonts.inter(fontWeight: FontWeight.w500),
  //               decoration: const InputDecoration(
  //                 isDense: true,
  //                 contentPadding: EdgeInsets.symmetric(
  //                   vertical: 8,
  //                   horizontal: 12,
  //                 ),
  //                 border: OutlineInputBorder(),
  //                 focusedBorder: OutlineInputBorder(
  //                   borderSide: const BorderSide(color: Colors.grey, width: 2),
  //                 ),
  //               ),
  //               onChanged: onQtyChanged,
  //             ),
  //           ),
  //           const SizedBox(width: 8),
  //           Text(
  //             '/ ${moItem['product_qty'] ?? 0} To Produce',
  //             style: GoogleFonts.inter(fontWeight: FontWeight.w500),
  //           ),
  //         ],
  //       );
  //
  //     case 'Responsible':
  //       return DropdownSearch<Map<String, dynamic>>(
  //         popupProps: PopupProps.menu(
  //           showSearchBox: true,
  //           searchFieldProps: TextFieldProps(
  //             decoration: InputDecoration(
  //               labelText: "Search Responsible",
  //               labelStyle: GoogleFonts.inter(
  //                 fontWeight: FontWeight.w500,
  //                 color: Color(0xFFC03355),
  //               ),
  //               prefixIcon: Icon(Icons.search),
  //               border: OutlineInputBorder(),
  //             ),
  //           ),
  //         ),
  //         items: users.map((p) => p.toJson()).toList(),
  //         itemAsString: (item) => item?['name'] ?? '',
  //         selectedItem: moItem['user_id'] != null && moItem['user_id'] is List
  //             ? {'id': moItem['user_id'][0], 'name': moItem['user_id'][1]}
  //             : null,
  //         onChanged: onUserChanged,
  //         dropdownDecoratorProps: DropDownDecoratorProps(
  //           dropdownSearchDecoration: InputDecoration(
  //             labelText: "Select Responsible",
  //             labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500),
  //             prefixIcon: Icon(Icons.person),
  //             border: OutlineInputBorder(),
  //             focusedBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(
  //                 color: Color(0xFFC03355),
  //                 width: 2,
  //               ),
  //             ),
  //             enabledBorder: OutlineInputBorder(
  //               borderRadius: BorderRadius.circular(8),
  //               borderSide: const BorderSide(
  //                 color: Colors.grey,
  //                 width: 1.5,
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //
  //     case 'Scheduled Date':
  //       return _buildDatePicker(context, onScheduleDateChanged);
  //
  //     case 'End':
  //       return _buildDatePicker(context, onEndDateChanged);
  //
  //     default:
  //       return TextField(
  //         autofocus: true,
  //         controller: TextEditingController(text: value),
  //         onSubmitted: (_) => onEditTapped?.call(),
  //       );
  //   }
  // }
  //
  // Widget _buildDatePicker(
  //   BuildContext context,
  //   ValueChanged<DateTime>? onDateChanged,
  // ) {
  //   return GestureDetector(
  //     onTap: () async {
  //       final initialDate = DateTime.tryParse(value) ?? DateTime.now();
  //       final pickedDate = await showDatePicker(
  //         context: context,
  //         initialDate: initialDate,
  //         firstDate: DateTime(2000),
  //         lastDate: DateTime(2100),
  //       );
  //       if (pickedDate != null && onDateChanged != null) {
  //         onDateChanged(pickedDate);
  //       }
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
  //       decoration: BoxDecoration(
  //         border: Border.all(color: Colors.grey),
  //         borderRadius: BorderRadius.circular(4),
  //
  //       ),
  //       child: Text(value, style: GoogleFonts.inter(fontSize: 16)),
  //     ),
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: isEditing
                ? _buildEditableWidget(context)
                : GestureDetector(
              onTap: isEditable ? () => onEditTapped?.call() : null,
              child: Text(
                value,
                style: GoogleFonts.inter(
                  color: isDark ? Colors.white70 : valueColor ?? Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableWidget(BuildContext context) {
    switch (label) {
      case 'Product':
        final selectedProductMap =
        moItem['product_id'] is List
            ? {
          'id': moItem['product_id'][0] ?? 0,
          'name': moItem['product_id'][1]?.toString() ?? '-'
        }
            : null;

        return DropdownSearch<Map<String, dynamic>>(
          key: ValueKey('product_${selectedProductMap?['id'] ?? 'null'}'),
          popupProps: PopupProps.menu(
            showSearchBox: true,
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                labelText: "Search Product",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          items: products.map((p) => p.toJson()).toList(),
          itemAsString: (item) => item?['name']?.toString() ?? '',
          selectedItem: selectedProductMap,
          onChanged: (value) => onProductChanged?.call(value),
        );

      case 'Bill of Material':
        final selectedBomMap =
        moItem['bom_id'] is List
            ? {
          'id': moItem['bom_id'][0] ?? 0,
          'name': moItem['bom_id'][1]?.toString() ?? '-'
        }
            : null;

        return DropdownSearch<Map<String, dynamic>>(
          key: ValueKey('bom_${selectedBomMap?['id'] ?? 'null'}'),
          popupProps: PopupProps.menu(
            showSearchBox: true,
            searchFieldProps: TextFieldProps(
              decoration: InputDecoration(
                labelText: "Search BOM",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          items: billOfMaterial.map((p) => p.toJson()).toList(),
          itemAsString: (item) => item?['name']?.toString() ?? '',
          selectedItem: selectedBomMap,
          onChanged: (value) => onBomChanged?.call(value),
        );

      case 'Quantity':
        return Row(
          children: [
            SizedBox(
              width: 80,
              child: TextFormField(
                keyboardType: TextInputType.number,
                initialValue: moItem['qty_produced']?.toString() ?? '0',
                onChanged: (val) => onQtyChanged?.call(val),
              ),
            ),
            const SizedBox(width: 8),
            Text('/ ${moItem['product_qty'] ?? 0} To Produce'),
          ],
        );

      case 'Responsible':
        final selectedUserMap =
        moItem['user_id'] is List
            ? {
          'id': moItem['user_id'][0] ?? 0,
          'name': moItem['user_id'][1]?.toString() ?? '-'
        }
            : null;

        return DropdownSearch<Map<String, dynamic>>(
          items: users.map((u) => u.toJson()).toList(),
          itemAsString: (item) => item?['name']?.toString() ?? '',
          selectedItem: selectedUserMap,
          onChanged: (value) => onUserChanged?.call(value),
        );

      case 'Scheduled Date':
        return _buildDatePicker(context, onScheduleDateChanged);

      case 'End':
        return _buildDatePicker(context, onEndDateChanged);

      default:
        return TextField(
          controller: TextEditingController(text: value),
          onSubmitted: (_) => onEditTapped?.call(),
        );
    }
  }

  Widget _buildDatePicker(BuildContext context, ValueChanged<DateTime>? onDateChanged) {
    return GestureDetector(
      onTap: () async {
        final initialDate = DateTime.tryParse(value) ?? DateTime.now();
        final pickedDate = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (pickedDate != null) onDateChanged?.call(pickedDate);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(value),
      ),
    );
  }
}
