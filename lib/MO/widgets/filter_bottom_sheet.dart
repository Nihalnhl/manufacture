import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class FilterBottomSheet extends StatelessWidget {
  final DateTime? initialScheduleDate;
  final DateTime? initialEndDate;
  final Function(DateTime?, DateTime?) onApply;
  final Function() onClear;
  final bool isFilterApplied;

  const FilterBottomSheet({
    super.key,
    required this.initialScheduleDate,
    required this.initialEndDate,
    required this.onApply,
    required this.onClear,
    required this.isFilterApplied,
  });

  @override
  Widget build(BuildContext context) {
    DateTime? modalScheduledDate = initialScheduleDate;
    DateTime? modalEndDate = initialEndDate;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StatefulBuilder(
      builder: (context, setModalState) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter Options',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white: Color(0xFFC03355),
                        ),
                      ),
                      if (isFilterApplied)
                        ElevatedButton(
                          onPressed: () {
                            onClear();
                            Navigator.pop(context);
                          },
                          child: Text(
                            "Clear Filter",
                            style: GoogleFonts.inter(
                              color: isDark ? Colors.white: Color(0xFFC03355),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      modalScheduledDate == null
                          ? 'Select Scheduled Date'
                          : DateFormat(
                              'yyyy-MM-dd',
                            ).format(modalScheduledDate!),
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: Icon(
                      Icons.calendar_today,
                      color: isDark ? Colors.white: Color(0xFFC03355),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: modalScheduledDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setModalState(() {
                          modalScheduledDate = picked;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      modalEndDate == null
                          ? 'Select End Date'
                          : DateFormat('yyyy-MM-dd').format(modalEndDate!),
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: Icon(
                      Icons.calendar_today,
                      color: isDark ? Colors.white: Color(0xFFC03355),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: modalEndDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setModalState(() {
                          modalEndDate = picked;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check),
                      label: Text(
                        'Apply Filter',
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC03355),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        onApply(modalScheduledDate, modalEndDate);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
