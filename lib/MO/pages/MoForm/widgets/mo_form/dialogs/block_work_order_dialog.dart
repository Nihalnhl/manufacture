import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';

import '../../../models/lost_reason.dart';

class BlockWorkOrderDialog extends StatefulWidget {
  final List<LostReason> lostReason;
  final bool isDraft;
  final Function(int?, String?) onBlock;

  const BlockWorkOrderDialog({
    super.key,
    required this.lostReason,
    required this.isDraft,
    required this.onBlock,
  });

  @override
  State<BlockWorkOrderDialog> createState() => _BlockWorkOrderDialogState();
}

class _BlockWorkOrderDialogState extends State<BlockWorkOrderDialog> {
  int? selectedReason;
  String? selectedReasonName;
  String description = '';
  String errorMessage = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Block Work Order',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownSearch<Map<String, dynamic>>(
                    popupProps: PopupProps.menu(
                      showSearchBox: true,
                      searchFieldProps: TextFieldProps(
                        decoration: const InputDecoration(
                          labelText: "Search Lost Reason",
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    items: widget.lostReason.map((p) => p.toJson()).toList(),
                    itemAsString: (item) => item?['name'] ?? '',
                    selectedItem: widget.lostReason
                        .firstWhere(
                          (element) => element.id == selectedReason,
                          orElse: () => LostReason(id: 0, name: ''),
                        )
                        .toJson(),
                    onChanged: (value) {
                      setState(() {
                        selectedReason = value?['id'];
                        selectedReasonName = value?['name'];
                      });
                    },
                    dropdownDecoratorProps: const DropDownDecoratorProps(
                      dropdownSearchDecoration: InputDecoration(
                        labelText: "Select Lost Reason",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    validator: (value) =>
                        value == null ? 'Please select a Lost Reason' : null,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                    onChanged: (value) {
                      description = value;
                    },
                  ),
                  if (errorMessage.isNotEmpty)
                    Text(
                      errorMessage,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (selectedReason == null) {
              setState(() {
                errorMessage = "Please select a lost reason.";
              });
              return;
            }
            widget.onBlock(selectedReason, description);
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text(
            'Block',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
