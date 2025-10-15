import 'dart:async';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoForm/models/stock_move.dart';
import 'package:odoo_manufacturing_app/WorkOrders/model/work_order.dart';
import '../../MoForm/models/bom.dart';
import '../../MoForm/models/product.dart';
import '../../MoForm/models/user_model.dart';
import '../../MoForm/models/work_center.dart';
import '../../MoForm/service/mo_form_service.dart';
import '../../MoForm/widgets/mo_form/detail_row_widget.dart';
import '../bloc/create_mo_bloc.dart';
import '../bloc/create_mo_event.dart';
import '../bloc/create_mo_state.dart';
import '../model/bom_model.dart';
import '../service/hive/models.dart';
import '../service/mo_list_service.dart';

class CreateMOViewPage extends StatefulWidget {
  const CreateMOViewPage({super.key});

  @override
  State<CreateMOViewPage> createState() => _CreateMOViewPageState();
}

class _CreateMOViewPageState extends State<CreateMOViewPage> {
  final TextEditingController _productQtyController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int? selectedProduct;
  int? selectedComponents;
  int? selectedWorkCenter;
  int? selectedBom;
  int? selectedUser;
  DateTime? scheduledDate;
  DateTime? endDate;
  String? errorMessage;
  String errorPopupMessage = '';
  String? selectedComponentName;
  bool isFormValid = false;
  String operation = '';
  String expectedDuration = '';
  String workCenter = '';

  List<Product> products = [];
  List<Bom> billOfMaterial = [];
  List<UserModel> users = [];
  List<StockMove> moveProducts = [];
  List<WorkCenter> workCenters = [];
  List<WorkOrder> workOrders = [];
  List<BomLineModel> bomComponents = [];
  List<BomLineModel> manualComponents = [];

  late TextEditingController _toConsumeController;
  late TextEditingController _operationController;
  late TextEditingController _expectedDurationController;
  String toConsume = "";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _toConsumeController = TextEditingController(text: '1.0');
    _operationController = TextEditingController();
    _expectedDurationController = TextEditingController(text: '00:00');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _toConsumeController.dispose();
    _operationController.dispose();
    _expectedDurationController.dispose();
    _productQtyController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      print("Hive.isBoxOpen('products')${Hive.isBoxOpen('products')}");
      final productBox = await Hive.openBox<HiveProduct>('products');
      final bomBox = await Hive.openBox<HiveBom>('bom');
      final userBox = await Hive.openBox<HiveUserModel>('users');
      final workCenterBox = await Hive.openBox<HiveWorkCenter>('workCenters');
      print("productBox${productBox.values}");
      print("bomBox${bomBox.values}");
      print("userBox${userBox.values}");
      print("workCenterBox${workCenterBox.values}");
      // Load cached Hive data if available
      if (productBox.isNotEmpty &&
          bomBox.isNotEmpty &&
          userBox.isNotEmpty &&
          workCenterBox.isNotEmpty) {
        // When reading from Hive:
        products = productBox.values
            .map((hiveP) => Product(id: hiveP.id, name: hiveP.name))
            .toList();

        billOfMaterial = bomBox.values
            .map((hiveB) => Bom(id: hiveB.id, name: hiveB.name))
            .toList();

        users = userBox.values
            .map((hiveU) => UserModel(id: hiveU.id, name: hiveU.name))
            .toList();

        workCenters = workCenterBox.values
            .map((hiveW) => WorkCenter(id: hiveW.id, name: hiveW.name))
            .toList();

        print("Loaded data from Hive cache");
      } else {
        // If Hive is empty, fetch from Odoo
        final odooService = MoFormService();
        await odooService.initializeClient();

        final fetchedProducts = await odooService.loadProducts();
        final fetchedBoms = await odooService.loadBom();
        final fetchedUsers = await odooService.loadUsers();
        final fetchedWorkCenters = await odooService.loadWorkCenters();

        // When saving to Hive:
        await productBox.clear();
        await productBox.addAll(
          fetchedProducts.map((p) => HiveProduct(id: p.id, name: p.name)),
        );

        await bomBox.clear();
        await bomBox.addAll(
          fetchedBoms.map((b) => HiveBom(id: b.id, name: b.name)),
        );

        await userBox.clear();
        await userBox.addAll(
          fetchedUsers.map((u) => HiveUserModel(id: u.id, name: u.name)),
        );

        await workCenterBox.clear();
        await workCenterBox.addAll(
          fetchedWorkCenters.map((w) => HiveWorkCenter(id: w.id, name: w.name)),
        );

        products = fetchedProducts;
        billOfMaterial = fetchedBoms;
        users = fetchedUsers;
        workCenters = fetchedWorkCenters;

        print("Loaded data from Odoo service and cached in Hive");
      }
    } catch (e, stack) {
      print("❌ Error loading initial data: $e");
      print(stack);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _validateForm() {
    setState(() {
      isFormValid = _formKey.currentState?.validate() ?? false;
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          scheduledDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  Widget _buildProductSelection() {
    final selected = selectedProduct != null
        ? products.firstWhere(
            (p) => p.id == selectedProduct,
            orElse: () => Product(id: selectedProduct!, name: 'Unknown'),
          )
        : null;

    final moItemProduct = selected != null
        ? {
            'product_id': [selected.id, selected.name],
          }
        : {'product_id': null};
    print("sssssssssssssssssssssssssss$selectedProduct");
    return DetailRowWidget(
      label: 'Product',
      value: selected != null ? selected.name : 'Select a product',

      isEditable: true,
      isEditing: true,
      moItem: moItemProduct,

      billOfMaterial: billOfMaterial,
      products: products,
      users: users,
      onEditTapped: () {},
      onProductChanged: (value) {
        setState(() {
          selectedProduct = value?['id'];
        });
        _validateForm();
      },
    );
  }

  Widget _buildQuantityField() {
    return DetailRowWidget(
      label: 'Quantity',
      value: _productQtyController.text.isEmpty
          ? '0'
          : _productQtyController.text,
      isEditable: true,
      isEditing: true,
      moItem: {'product_qty': 0, 'qty_produced': 0},
      billOfMaterial: billOfMaterial,
      products: products,
      users: users,
      onEditTapped: () {},
      onQtyChanged: (newValue) {
        setState(() {
          _productQtyController.text = newValue;
        });
        _validateForm();
      },
    );
  }

  Widget _buildBOMSelection() {
    print("productsproductsgggggggg$products");
    final selectedB = selectedBom != null
        ? billOfMaterial.firstWhere(
            (b) => b.id == selectedBom,
            orElse: () => Bom(id: selectedBom!, name: 'Unknown'),
          )
        : null;

    final moItemBom = selectedB != null
        ? {
            'bom_id': [selectedB.id, selectedB.name],
          }
        : {'bom_id': null};

    return DetailRowWidget(
      label: 'Bill of Material',
      value: selectedBom != null ? selectedB!.name : 'Select BOM',
      isEditable: true,
      isEditing: true,
      moItem: moItemBom,

      billOfMaterial: billOfMaterial,
      products: products,
      users: users,
      onEditTapped: () {},
      onBomChanged: (value) async {
        setState(() {
          selectedBom = value?['id'];
        });
        if (selectedBom != null) {
          final odooMoService = MoListService();
          await odooMoService.initializeClient();

          final components = await odooMoService.loadBomComponents(
            selectedBom!,
          );
          final componentProduct = await odooMoService.loadBomHeader(
            selectedBom!,
          );
          print("componentProduct$componentProduct");
          setState(() {
            bomComponents = components;
            selectedProduct = componentProduct?['variant_id'];
          });
          print("bomComponentsbomComponents$bomComponents");
        }
        _validateForm();
      },
    );
  }

  Widget _buildScheduledDate() {
    return DetailRowWidget(
      label: 'Scheduled Date',
      value: scheduledDate != null
          ? DateFormat('dd/MM/yyyy').format(scheduledDate!)
          : 'Select date',
      isEditable: true,
      isEditing: true,
      moItem: {'date_start': null},
      billOfMaterial: billOfMaterial,
      products: products,
      users: users,
      onEditTapped: () {},
      onScheduleDateChanged: (pickedDate) {
        setState(() {
          scheduledDate = pickedDate;
        });
      },
    );
  }

  Widget _buildEndDate() {
    return DetailRowWidget(
      label: 'End',
      value: endDate != null
          ? DateFormat('dd/MM/yyyy').format(endDate!)
          : 'Select date',
      isEditable: true,
      isEditing: true,
      moItem: {'date_finished': null},
      billOfMaterial: billOfMaterial,
      products: products,
      users: users,
      onEditTapped: () {},
      onEndDateChanged: (pickedDate) {
        setState(() {
          endDate = pickedDate;
        });
      },
    );
  }

  Widget _buildResponsibleSelection() {
    return DetailRowWidget(
      label: 'Responsible',
      value: selectedUser != null
          ? users.firstWhere((u) => u.id == selectedUser).name
          : 'Select responsible',
      isEditable: true,
      isEditing: true,
      moItem: {'user_id': null},
      billOfMaterial: billOfMaterial,
      products: products,
      users: users,
      onEditTapped: () {},
      onUserChanged: (value) {
        setState(() {
          selectedUser = value?['id'];
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LoadingAnimationWidget.fourRotatingDots(
                color: isDark ? Colors.white : const Color(0xFFC03355),
                size: 50,
              ),
              const SizedBox(height: 20),
              Text(
                "Loading data...",
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: isDark ? Colors.white : Color(0xFFC03355),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return RepositoryProvider(
      create: (_) => MoListService()..initializeClient(),
      child: BlocProvider(
        create: (context) => CreateMOBloC(context.read<MoListService>()),
        child: BlocConsumer<CreateMOBloC, CreateMOState>(
          listener: (context, state) {
            if (state.errorMessage.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(
                    state.errorMessage,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }

            if (state.isSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.green,
                  content: Text(
                    'Manufacturing Order created successfully!',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
              Navigator.of(context).pop(true);
            }
          },
          builder: (context, state) {
            if (state.isLoading && products.isEmpty) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            return Form(
              key: _formKey,
              onChanged: _validateForm,
              child: Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: Icon(
                      HugeIcons.strokeRoundedArrowLeft01,
                      color: isDark ? Colors.white : Colors.black,
                      size: 28,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  title: Text(
                    'Create MO',
                    style: GoogleFonts.inter(
                      // letterSpacing: 0.5,
                      color: isDark ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  automaticallyImplyLeading: false,
                  // backgroundColor: Colors.white,
                  actions: [
                    TextButton(
                      onPressed: () {
                        final allComponents = [
                          ...bomComponents,
                          ...manualComponents,
                        ];
                        final moData = {
                          'moCreate': {
                            'product_id': selectedProduct,
                            'product_qty':
                                int.tryParse(_productQtyController.text) ?? 1,
                            'bom_id': selectedBom,
                            'user_id': selectedUser,
                            'date_start': DateFormat(
                              'yyyy-MM-dd',
                            ).format(scheduledDate ?? DateTime.now()),
                            'date_finished': DateFormat(
                              'yyyy-MM-dd',
                            ).format(endDate ?? DateTime.now()),
                          },
                          'productData': allComponents.map((comp) {
                            return {
                              'product_id': comp.productId,
                              'product_uom_qty': comp.toConsume,
                            };
                          }).toList(),
                          'workOrderData': workOrders.map((wo) {
                            return {
                              'name': wo.operation,
                              'workcenter_id': wo.workCenterId,
                              'duration_expected': wo.expectedDuration,
                              'product_uom_id': 1,
                            };
                          }).toList(),
                        };
                        print("moDatamoDatamoData$moData");
                        context.read<CreateMOBloC>().add(
                          CreateManufacturingOrder(moData),
                        );
                      },
                      child: Text(
                        'CREATE',
                        style: GoogleFonts.inter(
                          color: isDark ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                body: DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.blue,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.edit_outlined,
                                      color: Colors.blue,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'DRAFT',
                                      style: GoogleFonts.inter(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 24),
                              if (errorMessage != null)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.red,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    errorMessage!,
                                    style: GoogleFonts.inter(
                                      color: isDark ? Colors.white : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                              _buildProductSelection(),
                              const SizedBox(height: 16),
                              _buildQuantityField(),
                              const SizedBox(height: 16),
                              _buildBOMSelection(),
                              const SizedBox(height: 16),
                              _buildScheduledDate(),
                              const SizedBox(height: 16),
                              _buildEndDate(),
                              const SizedBox(height: 16),
                              _buildResponsibleSelection(),

                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                      TabBar(
                        labelColor: isDark ? Colors.white : Color(0xFFC03355),
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: isDark
                            ? Colors.white
                            : Color(0xFFC03355),
                        tabs: [
                          Tab(text: "Components"),
                          Tab(text: "Work Orders"),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [_productTable(), _workOrderTable()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showAddWorkOrderDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Add Work Order",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
            ],
          ),
          content: Container(
            height: MediaQuery.of(context).size.height * 0.25,
            width: MediaQuery.of(context).size.width * 0.95,
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      if (errorPopupMessage != '')
                        Text(
                          errorPopupMessage,
                          style: GoogleFonts.inter(
                            color: isDark ? Colors.white : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      SizedBox(height: 10),
                      TextField(
                        controller: _operationController,
                        decoration: InputDecoration(
                          labelText: "Operation",
                          labelStyle: GoogleFonts.inter(
                            fontWeight: FontWeight.w500,
                          ),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          print("jjjjjjjjjj$val");
                          setState(() {
                            operation = val;
                          });
                        },
                      ),
                      SizedBox(height: 10),
                      DropdownSearch<Map<String, dynamic>>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          searchFieldProps: TextFieldProps(
                            decoration: InputDecoration(
                              labelText: "Search Work Center",
                              labelStyle: GoogleFonts.inter(
                                fontWeight: FontWeight.w500,
                              ),
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        items: workCenters.map((p) => p.toJson()).toList(),
                        itemAsString: (item) => item?['name'] ?? '',
                        onChanged: (value) {
                          selectedWorkCenter = value?['id'];
                          workCenter = value?['name'];
                        },
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: "Select Work Center",
                            labelStyle: GoogleFonts.inter(
                              fontWeight: FontWeight.w500,
                            ),
                            prefixIcon: Icon(Icons.work),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        validator: (value) => value == null
                            ? 'Please select a Work Center'
                            : null,
                      ),
                      SizedBox(height: 10),

                      TextField(
                        controller: _expectedDurationController,
                        decoration: InputDecoration(
                          labelText: "Expected Duration",
                          labelStyle: GoogleFonts.inter(
                            fontWeight: FontWeight.w500,
                          ),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) {
                          print("jjjjjjjjjj$val");
                          setState(() {
                            expectedDuration = val;
                          });
                        },
                      ),
                    ],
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
                      side: BorderSide(
                        color: isDark ? Colors.white : Color(0xFFC03355),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: Text(
                      "CANCEL",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Color(0xFFC03355),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: Text(
                      'SAVE',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFC03355),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () async {
                      if (_operationController.text.isEmpty) {
                        setState(() {
                          errorPopupMessage = "Please add operation";
                        });
                        Navigator.of(context).pop();
                        _showAddWorkOrderDialog();
                      } else if (selectedWorkCenter == null) {
                        setState(() {
                          errorPopupMessage = "Please choose work center";
                        });
                        Navigator.of(context).pop();
                        _showAddWorkOrderDialog();
                      } else {
                        setState(() {
                          errorPopupMessage = "";
                        });
                        final newOrder = WorkOrder(
                          id: DateTime.now().millisecondsSinceEpoch,
                          operation: operation,
                          workCenter: workCenter,
                          expectedDuration:
                              double.tryParse(expectedDuration) ?? 0.0,
                          realDuration: 0.0,
                          status: "ready",
                          product: '',
                          quantity: 0,
                          workCenterId: selectedWorkCenter!,
                        );
                        setState(() {
                          workOrders.add(newOrder);
                        });
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showAddProductDialog() {
    String product = '';
    String toConsume = '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Add Components",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              // IconButton(
              //   icon: Icon(
              //     Icons.close,
              //     color: isDark ? Colors.white : Color(0xFFBB2649),
              //   ),
              //   onPressed: () => Navigator.of(context).pop(),
              // ),
            ],
          ),
          content: Container(
            height: MediaQuery.of(context).size.height * 0.15,
            width: MediaQuery.of(context).size.width * 0.95,
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      if (errorPopupMessage != '')
                        Text(
                          errorPopupMessage,
                          style: GoogleFonts.inter(
                            color: isDark ? Colors.white : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      SizedBox(height: 10),
                      DropdownSearch<Map<String, dynamic>>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          searchFieldProps: TextFieldProps(
                            decoration: InputDecoration(
                              labelText: "Search Products",
                              labelStyle: GoogleFonts.inter(
                                fontWeight: FontWeight.w500,
                              ),
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        items: products.map((p) => p.toJson()).toList(),
                        itemAsString: (item) => item?['name'] ?? '',
                        onChanged: (value) {
                          selectedComponents = value?['id'];
                          selectedComponentName = value?['name'] ?? '';
                        },
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: "Select Product",
                            labelStyle: GoogleFonts.inter(
                              fontWeight: FontWeight.w500,
                            ),
                            prefixIcon: Icon(Icons.work),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        validator: (value) =>
                            value == null ? 'Please select a Product' : null,
                      ),
                      SizedBox(height: 10),
                      TextField(
                        controller: _toConsumeController,
                        decoration: InputDecoration(
                          labelText: "To Consume",
                          border: OutlineInputBorder(),
                          labelStyle: GoogleFonts.inter(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onChanged: (val) {
                          print("jjjjjjjjjj$val");
                          setState(() {
                            toConsume = val;
                          });
                        },
                      ),
                    ],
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
                      side: BorderSide(
                        color: isDark ? Colors.white : Color(0xFFC03355),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: Text(
                      "CANCEL",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Color(0xFFC03355),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: Text(
                      'SAVE',
                      style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFC03355),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      if (selectedComponents == null) {
                        setState(() {
                          errorPopupMessage = "Please choose product";
                        });
                        Navigator.of(context).pop();
                        _showAddProductDialog();
                      }
                      print(
                        "$selectedComponents${_toConsumeController.text}/xxxxxxxxxxxx",
                      );
                      if (selectedComponents != null &&
                          _toConsumeController.text.isNotEmpty) {
                        print("ddddddddddddddddddddddcccxx");
                        setState(() {
                          errorPopupMessage = '';
                          manualComponents.add(
                            BomLineModel(
                              productId: selectedComponents!,
                              productName: selectedComponentName!,
                              toConsume:
                                  double.tryParse(_toConsumeController.text) ??
                                  0.0,
                            ),
                          );
                        });
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _productTable() {
    final allComponents = [...bomComponents, ...manualComponents];
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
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
              ],
            ),
          ),
          const SizedBox(height: 12),

          ...allComponents.map((comp) {
            final productName = products
                .firstWhere(
                  (p) => p.id == comp.productId,
                  orElse: () => Product(id: comp.productId, name: "Unknown"),
                )
                .name;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: Row(
                children: [
                  Expanded(flex: 5, child: Text(productName)),
                  Expanded(flex: 2, child: Text(comp.toConsume.toString())),
                ],
              ),
            );
          }).toList(),

          GestureDetector(
            onTap: () {
              setState(() {
                errorPopupMessage = "";
              });
              _showAddProductDialog();
            },
            child: Text(
              "+ Add a line",
              style: GoogleFonts.inter(
                color: isDark ? Colors.white : Color(0xFFC03355),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _workOrderTable() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    errorPopupMessage = "";
                  });
                  _showAddWorkOrderDialog();
                },
                icon: const Icon(Icons.add, size: 20, color: Colors.white),
                label: Text(
                  'Add Work Order',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC03355),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: workOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.build, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'No Work Orders added yet',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: workOrders.length,
                  itemBuilder: (context, index) {
                    final order = workOrders[index];
                    Color statusColor = Colors.grey;
                    switch (order.status.toLowerCase()) {
                      case 'ready':
                        statusColor = Colors.blue;
                        break;
                      case 'done':
                        statusColor = Colors.green;
                        break;
                    }
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "Operation: ${order.operation}",
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    order.status,
                                    style: GoogleFonts.inter(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text("Work Center: ${order.workCenter}"),
                            const SizedBox(height: 4),
                            Text(
                              "Expected Duration: ${order.expectedDuration}",
                            ),
                            const SizedBox(height: 4),
                            Text("Real Duration: ${order.realDuration}"),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
