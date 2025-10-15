import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import '../../MO/widgets/shimmer_form_loading.dart';
import '../model/scrap.dart';
import '../service/scrap_service.dart';

class ScrapDetailPage extends StatefulWidget {
  final ScrapItem scrap;
  final Future<void> Function() refreshScrap;

  const ScrapDetailPage({
    super.key,
    required this.scrap,
    required this.refreshScrap,
  });

  @override
  State<ScrapDetailPage> createState() => _ScrapDetailPageState();
}

class _ScrapDetailPageState extends State<ScrapDetailPage> {
  List<Map<String, dynamic>> scrapItem = [];
  List<Map<String, dynamic>> productItem = [];
  List<Map<String, dynamic>> moItem = [];
  List<Map<String, dynamic>> companyItem = [];
  TextEditingController productController = TextEditingController();
  TextEditingController moController = TextEditingController();
  TextEditingController sourceController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController companyController = TextEditingController();
  TextEditingController quantityController = TextEditingController();

  // late TextEditingController productController;
  // late TextEditingController moController;
  // late TextEditingController sourceController;
  // late TextEditingController dateController;
  // late TextEditingController companyController;
  // late TextEditingController quantityController;
  bool isEditing = false;
  int? selectedProductId;
  String? selectedProductName;
  Map<String, dynamic>? selectedProduct;
  int? selectedMOId;
  String? selectedMOName;
  Map<String, dynamic>? selectedMO;
  int? selectedCompanyId;
  String? selectedCompanyName;
  Map<String, dynamic>? selectedCompany;
  DateTime? dateTime;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOnlineData();
  }

  Future<void> _loadOnlineData() async {
    setState(() {
      isLoading = true;
    });
    final odooScrapService = ScrapService();
    await odooScrapService.initializeClient();
    final scrapId = int.parse(widget.scrap.id.toString());
    final response = await odooScrapService.loadScrapForm(scrapId);
    final productResponse = await odooScrapService.loadProduct();
    final moResponse = await odooScrapService.loadMo();
    final companyResponse = await odooScrapService.loadCompany();

    if (!mounted) return;

    String formattedDate = 'N/A';
    if (response != null && response.isNotEmpty) {
      final dateDone = response[0]['date_done'];
      if (dateDone != null && dateDone is String && dateDone.isNotEmpty) {
        DateTime parsedDate = DateTime.parse("${dateDone}Z").toLocal();
        formattedDate = DateFormat('MM/dd/yyyy HH:mm:ss').format(parsedDate);
      }
    }
    print("formattedDateformattedDateformattedDate$formattedDate");

    setState(() {
      scrapItem = response ?? [];
      productItem = productResponse ?? [];
      moItem = moResponse ?? [];
      companyItem = companyResponse ?? [];
      if (scrapItem.isNotEmpty) {
        productController = TextEditingController(
          text: (scrapItem[0]['product_id'] != null &&
              scrapItem[0]['product_id'] is List &&
              scrapItem[0]['product_id'].length > 1)
              ? scrapItem[0]['product_id'][1].toString()
              : 'N/A',
        );
        selectedProduct =
            scrapItem[0]['product_id'] != null &&
                scrapItem[0]['product_id'] is List
            ? {
                'id': scrapItem[0]['product_id'][0],
                'name': scrapItem[0]['product_id'][1],
              }
            : null;
        moController = TextEditingController(
          text:
              (scrapItem[0]['production_id'] != null &&
                  scrapItem[0]['production_id'] is List &&
                  scrapItem[0]['production_id'].length > 1)
              ? scrapItem[0]['production_id'][1].toString()
              : 'N/A',
        );

        selectedMO =
            scrapItem[0]['production_id'] != null &&
                scrapItem[0]['production_id'] is List
            ? {
                'id': scrapItem[0]['production_id'][0],
                'name': scrapItem[0]['production_id'][1],
              }
            : null;
        final origin = scrapItem[0]['origin'];
        String originText;

        if (origin == null || origin == false) {
          originText = 'N/A';
        } else {
          originText = origin.toString();
        }

        sourceController = TextEditingController(text: originText);

        dateController = TextEditingController(text: formattedDate);
        companyController = TextEditingController(
          text: (scrapItem[0]['company_id'] != null &&
              scrapItem[0]['company_id'] is List &&
              scrapItem[0]['company_id'].length > 1)
              ? scrapItem[0]['company_id'][1].toString()
              : 'N/A',
        );
        selectedCompany =
            scrapItem[0]['company_id'] != null &&
                scrapItem[0]['company_id'] is List
            ? {
                'id': scrapItem[0]['company_id'][0],
                'name': scrapItem[0]['company_id'][1],
              }
            : null;
        quantityController = TextEditingController(
          text: scrapItem[0]['scrap_qty'].toString(),
        );
      }
    });
    setState(() {
      isLoading = false;
    });
  }

  Widget _buildEditableRow(String label, TextEditingController controller) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GestureDetector(
        onTap: () {
          if (scrapItem[0]['state'] == 'draft')
            setState(() {
              isEditing = true;
            });
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 130,
              child: Text(
                '$label: ',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            Expanded(
              child: isEditing
                  ? (label == "Product"
                        ? DropdownSearch<Map<String, dynamic>>(
                            key: const ValueKey("productDropdown"),
                            enabled: isEditing,
                            popupProps: PopupProps.menu(
                              showSearchBox: true,
                              searchFieldProps: TextFieldProps(
                                decoration: InputDecoration(
                                  labelText: "Search Product",
                                  labelStyle: GoogleFonts.inter(
                                    fontWeight: FontWeight.w400,
                                  ),
                                  prefixIcon: Icon(Icons.search),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            items: productItem,
                            itemAsString: (item) => item?['name'] ?? '',
                            selectedItem: selectedProduct,
                            onChanged: (value) {
                              setState(() {
                                selectedProduct = value;
                                if (value != null) {
                                  controller.text = value['name'];
                                  selectedProductId = value['id'];
                                  selectedProductName = value['name'];
                                }
                              });
                            },
                            dropdownDecoratorProps: DropDownDecoratorProps(
                              dropdownSearchDecoration: InputDecoration(
                                labelText: "Product",
                                labelStyle: GoogleFonts.inter(
                                  fontWeight: FontWeight.w400,
                                ),
                                prefixIcon: Icon(Icons.inventory_2),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            validator: (value) => value == null
                                ? 'Please select a product'
                                : null,
                          )
                        : label == "Manufacturing Order"
                        ? DropdownSearch<Map<String, dynamic>>(
                            key: const ValueKey("moDropdown"),
                            enabled: isEditing,
                            popupProps: PopupProps.menu(
                              showSearchBox: true,
                              searchFieldProps: TextFieldProps(
                                decoration: InputDecoration(
                                  labelText: "Search Manufacturing Order",
                                  labelStyle: GoogleFonts.inter(
                                    fontWeight: FontWeight.w400,
                                  ),
                                  prefixIcon: Icon(Icons.search),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            items: moItem,
                            itemAsString: (item) => item?['name'] ?? '',
                            selectedItem: selectedMO,
                            onChanged: (value) {
                              setState(() {
                                selectedMO = value;
                                if (value != null) {
                                  controller.text = value['name'];
                                  selectedMOId = value['id'];
                                  selectedMOName = value['name'];
                                }
                              });
                            },
                            dropdownDecoratorProps: DropDownDecoratorProps(
                              dropdownSearchDecoration: InputDecoration(
                                labelText: "Manufacturing Order",
                                labelStyle: GoogleFonts.inter(
                                  fontWeight: FontWeight.w400,
                                ),
                                prefixIcon: Icon(Icons.build_circle),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            validator: (value) => value == null
                                ? 'Please select a Manufacturing Order'
                                : null,
                          )
                        : label == "Company"
                        ? DropdownSearch<Map<String, dynamic>>(
                            key: const ValueKey("companyDropdown"),
                            enabled: isEditing,
                            popupProps: PopupProps.menu(
                              showSearchBox: true,
                              searchFieldProps: TextFieldProps(
                                decoration: InputDecoration(
                                  labelText: "Search Company",
                                  labelStyle: GoogleFonts.inter(
                                    fontWeight: FontWeight.w400,
                                  ),
                                  prefixIcon: Icon(Icons.search),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            items: companyItem,
                            itemAsString: (item) => item?['name'] ?? '',
                            selectedItem: selectedCompany,
                            onChanged: (value) {
                              setState(() {
                                selectedCompany = value;
                                if (value != null) {
                                  controller.text = value['name'];
                                  selectedCompanyId = value['id'];
                                  selectedCompanyName = value['name'];
                                }
                              });
                            },
                            dropdownDecoratorProps: DropDownDecoratorProps(
                              dropdownSearchDecoration: InputDecoration(
                                labelText: "Company",
                                labelStyle: GoogleFonts.inter(
                                  fontWeight: FontWeight.w400,
                                ),
                                prefixIcon: Icon(Icons.business),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            validator: (value) => value == null
                                ? 'Please select a Company'
                                : null,
                          )
                        : label == "Date"
                        ? TextFormField(
                            controller: controller,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: "Select Date & Time",
                              labelStyle: GoogleFonts.inter(
                                fontWeight: FontWeight.w400,
                              ),
                              prefixIcon: Icon(Icons.calendar_today),
                              border: OutlineInputBorder(),
                            ),
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );

                              if (pickedDate != null) {
                                TimeOfDay? pickedTime = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                );

                                if (pickedTime != null) {
                                  final combinedDateTime = DateTime(
                                    pickedDate.year,
                                    pickedDate.month,
                                    pickedDate.day,
                                    pickedTime.hour,
                                    pickedTime.minute,
                                  );

                                  controller?.text =
                                      "${combinedDateTime.toIso8601String().split('T')[0]} "
                                      "${combinedDateTime.hour.toString().padLeft(2, '0')}:"
                                      "${combinedDateTime.minute.toString().padLeft(2, '0')}:00";

                                  if (controller?.text.isNotEmpty ?? false) {
                                    dateTime = DateTime.parse(controller!.text);
                                  }
                                }
                              }
                            },
                          )
                        : label == "Company"
                        ? DropdownSearch<Map<String, dynamic>>(
                            key: const ValueKey("companyDropdown"),
                            enabled: isEditing,
                            popupProps: PopupProps.menu(
                              showSearchBox: true,
                              searchFieldProps: TextFieldProps(
                                decoration: InputDecoration(
                                  labelText: "Search Company",
                                  labelStyle: GoogleFonts.inter(
                                    fontWeight: FontWeight.w400,
                                  ),
                                  prefixIcon: Icon(Icons.search),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            items: companyItem,
                            itemAsString: (item) => item?['name'] ?? '',
                            selectedItem: selectedCompany,
                            onChanged: (value) {
                              setState(() {
                                selectedCompany = value;
                                if (value != null) {
                                  controller.text = value['name'];
                                  selectedCompanyId = value['id'];
                                  selectedCompanyName = value['name'];
                                }
                              });
                            },
                            dropdownDecoratorProps: DropDownDecoratorProps(
                              dropdownSearchDecoration: InputDecoration(
                                labelText: "Company",
                                labelStyle: GoogleFonts.inter(
                                  fontWeight: FontWeight.w400,
                                ),
                                prefixIcon: Icon(Icons.business),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            validator: (value) => value == null
                                ? 'Please select a Company'
                                : null,
                          )
                        : TextFormField(
                            controller: controller,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                            ),
                          ))
                  : Text(
                      controller.text,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: isDark? Colors.white70: Colors.black87,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop();
        widget.refreshScrap?.call();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Scrap Details',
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
              widget.refreshScrap();
            },
          ),
          actions: [
            if (isEditing)
              IconButton(
                onPressed: () async {
                  final scrapService = ScrapService();
                  await scrapService.initializeClient();
                  DateTime utcDateTime = dateTime!.toUtc();
                  String formattedDateTime =
                      "${utcDateTime.year.toString().padLeft(4, '0')}-"
                      "${utcDateTime.month.toString().padLeft(2, '0')}-"
                      "${utcDateTime.day.toString().padLeft(2, '0')} "
                      "${utcDateTime.hour.toString().padLeft(2, '0')}:"
                      "${utcDateTime.minute.toString().padLeft(2, '0')}:"
                      "${utcDateTime.second.toString().padLeft(2, '0')}";

                  print(
                    "ddddddddddddddddddddd${dateTime}${formattedDateTime}${{'product_id': selectedProductId ?? selectedProduct?['id'], 'production_id': selectedMOId ?? selectedMO?['id'], 'origin': sourceController.text, 'date_done': formattedDateTime, 'company_id': selectedCompanyId ?? selectedCompany?['id'], 'scrap_qty': quantityController.text ?? 0}}",
                  );
                  bool success = await scrapService.updateScrap(
                    scrapItem[0]['id'],
                    {
                      'product_id': selectedProductId ?? selectedProduct?['id'],
                      'production_id': selectedMOId ?? selectedMO?['id'],
                      'origin': sourceController.text,
                      'date_done': formattedDateTime,
                      'company_id': selectedCompanyId ?? selectedCompany?['id'],
                      'scrap_qty': quantityController.text,
                    },
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: success ? Colors.green : Colors.red,
                      content: Text(
                        success
                            ? 'Scrap updated successfully'
                            : 'Failed to update scrap',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );

                  if (success) {
                    await _loadOnlineData();
                    setState(() {
                      isEditing = false;
                    });
                  }
                },
                icon: Icon(
                  Icons.save,
                  color: isDark ? Colors.white : Color(0xFFC03355),
                ),
                tooltip: 'Save Changes',
              ),
          ],
        ),
        body: isLoading
            ? SizedBox(
          width: double.infinity,
          child: const LoadingFormShimmer(itemCount: 6),
        )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (scrapItem[0]['state'] != 'done')
                      ElevatedButton.icon(
                        onPressed: () async {
                          final scrapService = ScrapService();
                          await scrapService.initializeClient();
                          final response = await scrapService.validateScrap(
                            scrapItem[0]['id'],
                          );
                          print("fggggggresponseggggg$response");
                          if (response == true) {
                            await _loadOnlineData();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.green,
                                content: Text(
                                  'Scrap validated successfully',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          } else if (response is Map &&
                              response['res_model'] ==
                                  'stock.warn.insufficient.qty.scrap') {
                            print(
                              "scrapItem[0]['location_id']${scrapItem[0]['scrap_location_id']}",
                            );
                            final ctx = response['context'] ?? {};
                            final qty = ctx['default_quantity'] ?? '';
                            final uom = ctx['default_product_uom_name'] ?? '';

                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text(
                                  "Insufficient Quantity To Scrap",
                                ),
                                content: Text(
                                  "The product is not available in sufficient quantity.\n\n"
                                  "Do you confirm you want to scrap $qty $uom?\n\n"
                                  "This may lead to inconsistencies in your inventory.",
                                ),
                                actions: [
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isDark ? Color(0xFF2A2A2A) : Colors.white,
                                      foregroundColor: isDark ? Colors.white : Color(0xFFC03355),
                                    ),
                                    onPressed: () async {
                                      final scrapService = ScrapService();
                                      await scrapService.initializeClient();
                                      bool success = await scrapService
                                          .confirmScrap(
                                            scrapId: scrapItem[0]['id'],
                                            productId:
                                                selectedProductId ??
                                                selectedProduct?['id'],
                                            locationId:
                                                ctx['default_location_id'],
                                            uom: uom,
                                            qty: qty,
                                          );
                                      print("ssssssuccesssss$success");
                                      if (success) {
                                        await _loadOnlineData();
                                        Navigator.of(context).pop();
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            backgroundColor: Colors.green,
                                            content: Text(
                                              'Scrap validated successfully',
                                              style: GoogleFonts.inter(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        );
                                      } else {
                                        Navigator.of(context).pop();
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            backgroundColor: Colors.green,
                                            content: Text(
                                              'Something went wrong, Please try again later',
                                              style: GoogleFonts.inter(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: Text(
                                      "Confirm",
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );

                            if (confirmed == true) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.orange,
                                  content: Text(
                                    "Scrap forced despite insufficient quantity",
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.green,
                                content: Text(
                                  'Something went wrong, Please try again later',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.check_circle, size: 20),
                        label: Text(
                          "Validate",
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 24,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: isDark ? Color(0xFF2A2A2A) : Colors.white,
                          foregroundColor: isDark ? Colors.white : Color(0xFFC03355),
                          elevation: 4,
                          shadowColor: Colors.black.withOpacity(0.25),
                          textStyle: const TextStyle(letterSpacing: 0.5),
                        ),
                      ),
                    const SizedBox(height: 24),
                    _buildHeader(
                      scrapItem[0]['name'],
                      _getStatus(scrapItem[0]['state'])['text']!,
                      _getStatus(scrapItem[0]['state'])['color']!,
                    ),
                    const SizedBox(height: 24),
                    _buildEditableRow('Product', productController),
                    _buildEditableRow('Manufacturing Order', moController),
                    _buildEditableRow('Source Document', sourceController),
                    _buildEditableRow('Date', dateController),
                    _buildEditableRow('Company', companyController),
                    _buildEditableRow('Quantity', quantityController),
                  ],
                ),
              ),
      ),
    );
  }

  Map<String, dynamic> _getStatus(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return {'text': 'Draft', 'color': Colors.blue};
      case 'done':
        return {'text': 'Done', 'color': Colors.green};
      default:
        return {'text': status.toUpperCase(), 'color': Colors.grey};
    }
  }

  Widget _buildHeader(String name, String statusText, Color statusColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: GoogleFonts.inter(
              fontSize: 24,
              color: isDark? Colors.white60:Color(0xFFC03355),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.2),
            border: Border.all(color: statusColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            statusText,
            style: GoogleFonts.inter(
              color: statusColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(fontSize: 16, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
