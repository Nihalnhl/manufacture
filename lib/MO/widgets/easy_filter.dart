import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EasyFilterBar extends StatelessWidget {
  final String? selectedStatus;
  final Function(String?) onSelected;

  const EasyFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statuses = ["Raw Materials", "Work in Progress", "Finished Goods"];
    final screenWidth = MediaQuery.of(context).size.width;
    print("screenWidthscreenWidth$screenWidth");
    double fontSize;
    if (screenWidth < 450) {
      fontSize = 11;
    } else if (screenWidth < 600) {
      fontSize = 13;
    } else if (screenWidth < 900) {
      fontSize = 15;
    } else {
      fontSize = 17;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Wrap(
        spacing: 8.0,
        children: statuses.map((status) {
          final isSelected = selectedStatus == status;

          return ChoiceChip(
            label: Text(status),
            selected: isSelected,
            selectedColor: isDark ? Colors.grey[800]! : const Color(0xFFC03355),
            backgroundColor: isDark
                ? const Color(0xFF2A2A2A)
                : const Color(0xffF8FAFB),
            labelStyle: GoogleFonts.inter(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white : Colors.black),
            ),
            avatar: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : null,
            onSelected: (selected) {
              onSelected(selected ? status : null);
            },
          );
        }).toList(),
      ),
    );
  }
}
