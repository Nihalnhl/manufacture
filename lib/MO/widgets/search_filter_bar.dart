import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../pages/MoList/bloc/mo_list_bloc.dart';
import '../pages/MoList/bloc/mo_list_event.dart';
import '../pages/MoList/pages/mo_list.dart';
import '../services/manufacturing_order_service.dart';
import 'filter_bottom_sheet.dart';

class SearchFilterBar extends StatefulWidget {
  final TextEditingController searchController;
  final DateTime? selectedScheduleDate;
  final DateTime? selectedEndDate;
  final bool isFilterApplied;
  final Function(DateTime?, DateTime?, bool, String) onFilterApplied;
  final VoidCallback onClearFilter;
  final String selectedView;

  const SearchFilterBar({
    super.key,
    required this.searchController,
    required this.selectedScheduleDate,
    required this.selectedEndDate,
    required this.isFilterApplied,
    required this.onFilterApplied,
    required this.onClearFilter,
    required this.selectedView,
  });

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  final ManufacturingOrderService _odooService = ManufacturingOrderService();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    print("selectedViewselectedView${widget.selectedView}");
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isDark ? const Color(0xFF2A2A2A) : const Color(0xffF8FAFB),
                border: Border.all(color: Colors.transparent, width: 1),
              ),
              child: TextField(
                controller: widget.searchController,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  hintText: 'Search Manufacturing Orders...',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white : Color(0xff1E1E1E),
                    fontFamily: GoogleFonts.inter().fontFamily,
                    fontWeight: FontWeight.w400,
                    fontStyle: FontStyle.normal,
                    fontSize: 15,
                    height: 1.0,
                    letterSpacing: 0.0,
                  ),
                  prefixIcon: IconButton(
                    icon: Icon(
                      HugeIcons.strokeRoundedFilterHorizontal,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      size: 18,
                    ),
                    tooltip: 'Filter & Group By',
                    onPressed: () {
                      final parentContext = context;
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) => FilterBottomSheet(
                          initialScheduleDate: widget.selectedScheduleDate,
                          initialEndDate: widget.selectedEndDate,
                          onClear: widget.onClearFilter,
                          isFilterApplied: widget.isFilterApplied,
                          onApply: (modalScheduledDate, modalEndDate) {
                            print("ddddddddddw2222222222222");
                            widget.onFilterApplied(
                              modalScheduledDate,
                              modalEndDate,
                              true,
                              widget.searchController.text,
                            );
                            parentContext.read<MOListBloc>().add(
                              FetchMOList(
                                searchTerm: widget.searchController.text,
                                scheduledDate: modalScheduledDate,
                                endDate: modalEndDate,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFFC03355)),
                  ),
                ),
                onChanged: (value) async {
                  (context.findAncestorStateOfType<MOListViewState>())
                      ?.applyCalendarFilter(
                        value,
                        widget.selectedScheduleDate,
                        widget.selectedEndDate,
                      );
                  context.read<MOListBloc>().add(
                    FetchMOList(
                      searchTerm: value,
                      scheduledDate: widget.selectedScheduleDate,
                      endDate: widget.selectedEndDate,
                    ),
                  );
                },
              ),
            ),
          ),
          // const SizedBox(width: 10),
          // if (widget.isFilterApplied)
          //   Container(
          //     decoration: BoxDecoration(
          //       color: Colors.red,
          //       borderRadius: BorderRadius.circular(8.0),
          //     ),
          //     child: TextButton(
          //       onPressed: widget.onClearFilter,
          //       child: Row(
          //         mainAxisSize: MainAxisSize.min,
          //         children: const [
          //           Icon(Icons.close, color: Colors.white, size: 18),
          //           SizedBox(width: 4),
          //           Text(
          //             'Clear',
          //             style: TextStyle(color: Colors.white, fontSize: 14),
          //           ),
          //         ],
          //       ),
          //     ),
          //   )
          // else
          //   Container(
          //     decoration: BoxDecoration(
          //       color: const Color(0xFFB5314E),
          //       borderRadius: BorderRadius.circular(8.0),
          //     ),
          //     child: IconButton(
          //       icon: const Icon(Icons.tune, color: Colors.white),
          //       onPressed: () {
          //         final parentContext = context;
          //         showModalBottomSheet(
          //           context: context,
          //           isScrollControlled: true,
          //           builder: (context) => FilterBottomSheet(
          //             initialScheduleDate: widget.selectedScheduleDate,
          //             initialEndDate: widget.selectedEndDate,
          //             onApply: (modalScheduledDate, modalEndDate) {
          //               print("ddddddddddw2222222222222");
          //               widget.onFilterApplied(modalScheduledDate, modalEndDate, true,widget.searchController.text);
          //               // context.findAncestorStateOfType<MOListViewState>()?.applyCalendarFilter(
          //               //   widget.searchController.text,
          //               //   modalScheduledDate,
          //               //   modalEndDate,
          //               // );
          //               // (context.findAncestorStateOfType<MOListViewState>())
          //               //     ?.applyCalendarFilter(
          //               //   widget.searchController.text,
          //               //   modalScheduledDate,
          //               //   modalEndDate,
          //               // );
          //               parentContext.read<MOListBloc>().add(
          //                 FetchMOList(
          //                   searchTerm: widget.searchController.text,
          //                   scheduledDate: modalScheduledDate,
          //                   endDate: modalEndDate,
          //                 ),
          //               );
          //             },
          //           ),
          //         );
          //       },
          //     ),
          //   ),
        ],
      ),
    );
  }
}
