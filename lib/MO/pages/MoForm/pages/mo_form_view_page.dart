import 'dart:async';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:hugeicons/hugeicons.dart';

import 'package:odoo_manufacturing_app/MO/widgets/shimmer_form_loading.dart';

import '../../../../Dashboard/services/settings_storage_service.dart';
import '../../MoList/service/hive/models.dart';
import '../bloc/mo_form/mo_form_bloc.dart';
import '../bloc/mo_form/mo_form_event.dart';
import '../bloc/mo_form/mo_form_state.dart';
import '../models/bom.dart';
import '../models/mo_work_order.dart';
import '../models/product.dart';
import '../models/user_model.dart';
import '../models/work_center.dart';
import '../service/app_lifecycle_service.dart';
import '../service/background_timer_service.dart';
import '../service/mo_form_service.dart';
import '../widgets/mo_form/buttons_widget.dart';
import '../widgets/mo_form/detail_row_widget.dart';
import '../widgets/mo_form/product_table_widget.dart';
import '../widgets/mo_form/smart_tabs_widget.dart';
import 'package:intl/intl.dart';

class MOFormViewPage extends StatefulWidget {
  final Map<String, dynamic> moItem;
  final Future<void> Function()? refreshMo;

  const MOFormViewPage({super.key, required this.moItem, this.refreshMo});

  @override
  State<MOFormViewPage> createState() => _MOFormViewPageState();
}

class _MOFormViewPageState extends State<MOFormViewPage> {
  bool enableManufacturingDeadline = true;
  bool enableOrderDeadline = true;
  bool showOverviewSmartTab = true;
  bool showProductMoveSmartTab = true;
  bool showTraceabilitySmartTab = true;
  String? editingField;
  List<dynamic> moItem = [];
  List<dynamic> scrapProduct = [];
  List<Bom> billOfMaterial = [];
  List<UserModel> users = [];
  List<Product> products = [];
  List<WorkCenter> workCenters = [];
  List<MoWorkOrder> workOrders = [];
  int? updatedProduct;
  int? updatedBom;
  int? updatedUser;
  String? updatedQty;
  DateTime? updatedScheduleDate;
  DateTime? updatedEndDate;
  Set<int> blockedWorkOrderIds = {};

  bool get isDraft => moItem.isNotEmpty && moItem[0]['state'] == 'draft';

  bool get isDone => moItem.isNotEmpty && moItem[0]['state'] == 'done';
  Map<int, Duration> _realDurations = {};
  Map<int, Timer> _timers = {};
  Set<int> _startedWorkOrders = {};
  String errorMessage = '';
  late BackgroundTimerService _timerService;
  StreamSubscription<Map<int, Duration>>? _durationSubscription;
  late AppLifecycleService _lifecycleService;

  @override
  void initState() {
    super.initState();
    _timerService = BackgroundTimerService();
    _timerService.initialize();

    _lifecycleService = AppLifecycleService(_timerService);
    _lifecycleService.startListening();

    _setupDurationListener();
    _loadOnlineData();
  }

  void _setupDurationListener() {
    _durationSubscription = _timerService.durationStream.listen((durations) {
      if (mounted) {
        setState(() {
          print('Duration update received: ${durations.length} timers active');
        });
      }
    });
  }

  @override
  void dispose() {
    _durationSubscription?.cancel();
    _timerService.dispose();
    _lifecycleService.stopListening();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (moItem.isNotEmpty) {
      _refreshWorkOrders();
    }
  }

  Future<void> _refreshWorkOrders() async {
    final odooMoService = MoFormService();
    await odooMoService.initializeClient();
    final moId = int.parse(widget.moItem['id'].toString());
    final updatedWorkOrders = await odooMoService.loadWorkOrders(moId);

    if (mounted) {
      setState(() {
        workOrders = updatedWorkOrders;
      });
    }
  }

  // Future<void> _loadOnlineData() async {
  //   final settingsStorageService = SettingsStorageService();
  //   await settingsStorageService.initialize();
  //   setState(() {
  //     enableManufacturingDeadline =
  //         settingsStorageService.getBool('enableManufacturingDeadline') ?? true;
  //     enableOrderDeadline =
  //         settingsStorageService.getBool('enableOrderDate') ?? true;
  //     showOverviewSmartTab =
  //         settingsStorageService.getBool('showOverviewSmartTab') ?? true;
  //     showProductMoveSmartTab =
  //         settingsStorageService.getBool('showProductMoveSmartTab') ?? true;
  //     showTraceabilitySmartTab =
  //         settingsStorageService.getBool('showTraceabilitySmartTab') ?? true;
  //   });
  //   final odooMoService = MoFormService();
  //   await odooMoService.initializeClient();
  //   final moId = int.parse(widget.moItem['id'].toString());
  //   moItem = await odooMoService.loadMo(moId);
  //   products = await odooMoService.loadProducts();
  //   billOfMaterial = await odooMoService.loadBom();
  //   users = await odooMoService.loadUsers();
  //   workCenters = await odooMoService.loadWorkCenters();
  //   workOrders = await odooMoService.loadWorkOrders(moId);
  //   setState(() {});
  // }
  Future<void> _loadOnlineData() async {
    try {
      final productBox = await Hive.openBox<HiveProduct>('products');
      print("productBox${productBox.values}");
      final bomBox = await Hive.openBox<HiveBom>('bom');
      final userBox = await Hive.openBox<HiveUserModel>('users');
      final workCenterBox = await Hive.openBox<HiveWorkCenter>('workCenters');
      final odooService = MoFormService();
      await odooService.initializeClient();
      final moId = int.parse(widget.moItem['id'].toString());
      moItem = await odooService.loadMo(moId);
      workOrders = await odooService.loadWorkOrders(moId);

      if (productBox.isNotEmpty &&
          bomBox.isNotEmpty &&
          userBox.isNotEmpty &&
          workCenterBox.isNotEmpty) {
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


        // final moId = int.parse(widget.moItem['id'].toString());
        // moItem = await odooService.loadMo(moId);
        final fetchedProducts = await odooService.loadProducts();
        final fetchedBoms = await odooService.loadBom();
        final fetchedUsers = await odooService.loadUsers();
        final fetchedWorkCenters = await odooService.loadWorkCenters();
        // workOrders = await odooService.loadWorkOrders(moId);

        await productBox.clear();
        await productBox.addAll(
            fetchedProducts.map((p) => HiveProduct(id: p.id, name: p.name)));
        await bomBox.clear();
        await bomBox.addAll(
            fetchedBoms.map((b) => HiveBom(id: b.id, name: b.name)));
        await userBox.clear();
        await userBox.addAll(
            fetchedUsers.map((u) => HiveUserModel(id: u.id, name: u.name)));
        await workCenterBox.clear();
        await workCenterBox.addAll(
            fetchedWorkCenters.map((w) => HiveWorkCenter(id: w.id, name: w.name)));

        products = fetchedProducts;
        billOfMaterial = fetchedBoms;
        users = fetchedUsers;
        workCenters = fetchedWorkCenters;

        print("Loaded data from Odoo service and cached in Hive");
      }
      // final settingsStorageService = SettingsStorageService();
      // await settingsStorageService.initialize();
      // setState(() {
      //   enableManufacturingDeadline =
      //       settingsStorageService.getBool('enableManufacturingDeadline') ??
      //       true;
      //   enableOrderDeadline =
      //       settingsStorageService.getBool('enableOrderDate') ?? true;
      //   showOverviewSmartTab =
      //       settingsStorageService.getBool('showOverviewSmartTab') ?? true;
      //   showProductMoveSmartTab =
      //       settingsStorageService.getBool('showProductMoveSmartTab') ?? true;
      //   showTraceabilitySmartTab =
      //       settingsStorageService.getBool('showTraceabilitySmartTab') ?? true;
      // });
      //
      // final odooMoService = MoFormService();
      // await odooMoService.initializeClient();
      // final moId = int.parse(widget.moItem['id'].toString());
      // moItem = await odooMoService.loadMo(moId);
      // products = await odooMoService.loadProducts();
      // billOfMaterial = await odooMoService.loadBom();
      // users = await odooMoService.loadUsers();
      // workCenters = await odooMoService.loadWorkCenters();
      // workOrders = await odooMoService.loadWorkOrders(moId);
      // setState(() {});
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load data: $e';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Widget _buildStatusIndicator(String status) {
  //   final isDark = Theme.of(context).brightness == Brightness.dark;
  //   Color getStatusColor(String status) {
  //     switch (status.toLowerCase()) {
  //       case 'draft':
  //         return isDark ? Colors.white : Color(0xFFC03355);
  //       case 'confirmed':
  //         return isDark ? Colors.white : Color(0xFFC03355);
  //       case 'progress':
  //         return isDark ? Colors.white : Color(0xFFC03355);
  //       case 'done':
  //         return isDark ? Colors.white : Color(0xFFC03355);
  //       case 'cancel':
  //         return isDark ? Colors.white : Color(0xFFC03355);
  //       default:
  //         return Colors.grey;
  //     }
  //   }
  //
  //   String getStatusText(String status) {
  //     switch (status.toLowerCase()) {
  //       case 'draft':
  //         return 'DRAFT';
  //       case 'confirmed':
  //         return 'CONFIRMED';
  //       case 'progress':
  //         return 'IN PROGRESS';
  //       case 'to_close':
  //         return 'TO CLOSE';
  //       case 'done':
  //         return 'COMPLETED';
  //       case 'cancel':
  //         return 'CANCELLED';
  //       default:
  //         return status.toUpperCase();
  //     }
  //   }
  //
  //   final statusColor = getStatusColor(status);
  //   final statusText = getStatusText(status);
  //
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       const Expanded(
  //         child: Text(
  //           '',
  //           style: TextStyle(
  //             fontSize: 18,
  //             fontWeight: FontWeight.bold,
  //             color: Color(0xFFC03355),
  //           ),
  //         ),
  //       ),
  //       Container(
  //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //         decoration: BoxDecoration(
  //           color: statusColor.withOpacity(0.1),
  //           borderRadius: BorderRadius.circular(20),
  //           border: Border.all(color: statusColor, width: 1),
  //         ),
  //         child: Row(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Icon(
  //               _getStatusIcon(status.toLowerCase()),
  //               color: statusColor,
  //               size: 16,
  //             ),
  //             const SizedBox(width: 6),
  //             Text(
  //               statusText,
  //               style: GoogleFonts.inter(
  //                 color: statusColor,
  //                 fontWeight: FontWeight.bold,
  //                 fontSize: 14,
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildStatusIndicator(String status) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color getStatusColor(String status) {
      if (status.isEmpty) return Colors.grey; // Handle empty status
      switch (status.toLowerCase()) {
        case 'draft':
          return isDark ? Colors.white : Color(0xFFC03355);
        case 'confirmed':
          return isDark ? Colors.white : Color(0xFFC03355);
        case 'progress':
          return isDark ? Colors.white : Color(0xFFC03355);
        case 'done':
          return isDark ? Colors.white : Color(0xFFC03355);
        case 'cancel':
          return isDark ? Colors.white : Color(0xFFC03355);
        default:
          return Colors.grey;
      }
    }

    String getStatusText(String status) {
      if (status.isEmpty) return 'UNKNOWN'; // Handle empty status
      switch (status.toLowerCase()) {
        case 'draft':
          return 'DRAFT';
        case 'confirmed':
          return 'CONFIRMED';
        case 'progress':
          return 'IN PROGRESS';
        case 'to_close':
          return 'TO CLOSE';
        case 'done':
          return 'COMPLETED';
        case 'cancel':
          return 'CANCELLED';
        default:
          return status.toUpperCase();
      }
    }

    final statusColor = getStatusColor(status);
    final statusText = getStatusText(status);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: Text(
            '',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFFC03355),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getStatusIcon(status.toLowerCase()),
                color: statusColor,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                statusText,
                style: GoogleFonts.inter(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'draft':
        return Icons.edit_outlined;
      case 'confirmed':
        return Icons.check_circle_outline;
      case 'progress':
        return Icons.play_circle_outline;
      case 'to_close':
        return Icons.close;
      case 'done':
        return Icons.check_circle;
      case 'cancel':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: () async {
        await widget.refreshMo?.call();
        return true;
      },
      child: BlocProvider(
        create: (context) => MoFormBloc(
          context.read<MoFormService>(),
          context.read<SettingsStorageService>(),
        )..add(LoadMoFormData(int.parse(widget.moItem['id'].toString()))),
        child: BlocConsumer<MoFormBloc, MoFormState>(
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
          },
          builder: (context, state) {
            String currentState =
                state.moItem.isNotEmpty && state.moItem[0]['state'] != null
                ? state.moItem[0]['state'].toString().toUpperCase()
                : (moItem.isNotEmpty && moItem[0]['state'] != null
                      ? moItem[0]['state'].toString().toUpperCase()
                      : 'DRAFT');
            return DefaultTabController(
              length: 2,
              child: Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    icon: Icon(
                      HugeIcons.strokeRoundedArrowLeft01,
                      color: isDark ? Colors.white : Colors.black,
                      size: 28,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.refreshMo!();
                    },
                  ),
                  title: Text(
                    widget.moItem['name'] ?? 'Manufacturing Order',
                    style: GoogleFonts.inter(
                      // letterSpacing: 0.5,
                      color: isDark ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  actions: [
                    if (editingField != null)
                      IconButton(
                        icon: Icon(
                          Icons.save,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        tooltip: 'Save',
                        onPressed: () {
                          final updatedDetails = {
                            'product_id':
                                updatedProduct ??
                                (state.moItem.isNotEmpty &&
                                        state.moItem[0]['product_id'] is List
                                    ? state.moItem[0]['product_id'][0]
                                    : null),
                            'bom_id':
                                updatedBom ??
                                (state.moItem.isNotEmpty &&
                                        state.moItem[0]['bom_id'] is List
                                    ? state.moItem[0]['bom_id'][0]
                                    : null),
                            'user_id':
                                updatedUser ??
                                (state.moItem.isNotEmpty &&
                                        state.moItem[0]['user_id'] is List
                                    ? state.moItem[0]['user_id'][0]
                                    : null),
                            'qty_produced':
                                updatedQty ?? state.moItem[0]['qty_produced'],
                            'date_start':
                                updatedScheduleDate ??
                                state.moItem[0]['date_start'],
                            'date_finished':
                                updatedEndDate ??
                                state.moItem[0]['date_finished'],
                          };
                          context.read<MoFormBloc>().add(
                            UpdateManufacturingDetails(
                              updatedDetails,
                              int.parse(moItem[0]['id'].toString()),
                            ),
                          );
                          editingField = null;
                        },
                      ),
                  ],
                ),
                body: state.isLoading
                    ? SizedBox(
                        width: double.infinity,
                        child: const LoadingFormShimmer(itemCount: 6),
                      )
                    : errorMessage.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              errorMessage,
                              style: GoogleFonts.inter(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  errorMessage = '';
                                });
                                _loadOnlineData();
                              },
                              child: Text(
                                'Retry',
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
                        ),
                      )
                    : NestedScrollView(
                        headerSliverBuilder: (context, innerBoxIsScrolled) => [
                          SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF2A2A2A)
                                        : const Color(0xffF8FAFB),
                                    border: Border(
                                      bottom: BorderSide(
                                        color: isDark
                                            ? const Color(0xFF2A2A2A)
                                            : const Color(0xffF8FAFB),
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  child:
                                      moItem.isNotEmpty &&
                                          moItem[0]['state'] != null
                                      ? _buildStatusIndicator(currentState)
                                      : const Text('No status available'),
                                ),

                                const SizedBox(height: 16),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child:
                                      moItem.isNotEmpty &&
                                          state.moItem.isNotEmpty
                                      ? SmartTabsWidget(
                                          moItem: state.moItem,
                                          unbuildOrders: state.unbuildOrders,
                                          scrapProduct: state.scrapProduct,
                                        )
                                      : const Text('No tabs available'),
                                ),

                                const SizedBox(height: 16),
                                moItem.isNotEmpty
                                    ? ButtonsWidget()
                                    : const SizedBox(),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (moItem.isNotEmpty) ...[
                                        DetailRowWidget(
                                          label: 'Product',
                                          value: moItem[0]['product_id'] is List
                                              ? moItem[0]['product_id'][1]
                                              : '-',
                                          isEditable:
                                              moItem.isNotEmpty &&
                                              moItem[0]['state'] != 'done' &&
                                              moItem[0]['state'] != 'cancel',
                                          isEditing: editingField == 'Product',
                                          moItem: moItem[0],
                                          billOfMaterial: billOfMaterial,
                                          products: products,
                                          users: users,
                                          onEditTapped: () {
                                            setState(
                                              () => editingField = 'Product',
                                            );
                                          },
                                          onProductChanged: (value) {
                                            setState(() {
                                              updatedProduct = value?['id'];
                                              moItem[0]['product_id'] = [
                                                value?['id'],
                                                value?['name'],
                                              ];
                                            });
                                          },
                                        ),
                                        DetailRowWidget(
                                          label: 'Quantity',
                                          value:
                                              '${moItem[0]['qty_produced'] ?? 0} / ${moItem[0]['product_qty'] ?? 0} To Produce',
                                          isEditable:
                                              moItem.isNotEmpty &&
                                              moItem[0]['state'] != 'done' &&
                                              moItem[0]['state'] != 'cancel',
                                          isEditing: editingField == 'Quantity',
                                          moItem: moItem[0],
                                          billOfMaterial: billOfMaterial,
                                          products: products,
                                          users: users,
                                          onEditTapped: () {
                                            setState(
                                              () => editingField = 'Quantity',
                                            );
                                          },
                                          onQtyChanged: (newValue) {
                                            setState(() {
                                              updatedQty = newValue;
                                              moItem[0]['qty_produced'] =
                                                  int.tryParse(newValue) ?? 0;
                                            });
                                          },
                                        ),
                                        DetailRowWidget(
                                          label: 'Bill of Material',
                                          value: moItem[0]['bom_id'] is List
                                              ? moItem[0]['bom_id'][1]
                                                    .toString()
                                              : '-',
                                          isEditable:
                                              moItem.isNotEmpty &&
                                              moItem[0]['state'] != 'done' &&
                                              moItem[0]['state'] != 'cancel',
                                          isEditing:
                                              editingField ==
                                              'Bill of Material',
                                          moItem: moItem[0],
                                          billOfMaterial: billOfMaterial,
                                          products: products,
                                          users: users,
                                          onEditTapped: () {
                                            setState(
                                              () => editingField =
                                                  'Bill of Material',
                                            );
                                          },
                                          onBomChanged: (value) {
                                            setState(() {
                                              updatedBom = value?['id'];
                                              moItem[0]['bom_id'] = [
                                                value?['id'],
                                                value?['name'],
                                              ];
                                            });
                                          },
                                        ),
                                        if (enableOrderDeadline)
                                          DetailRowWidget(
                                            label: 'Scheduled Date',
                                            value: _formatDate(
                                              moItem[0]['date_start'],
                                            ),
                                            isEditable:
                                                moItem.isNotEmpty &&
                                                moItem[0]['state'] != 'done' &&
                                                moItem[0]['state'] != 'cancel',
                                            isEditing:
                                                editingField ==
                                                'Scheduled Date',
                                            moItem: moItem[0],
                                            billOfMaterial: billOfMaterial,
                                            products: products,
                                            users: users,
                                            onEditTapped: () {
                                              setState(
                                                () => editingField =
                                                    'Scheduled Date',
                                              );
                                            },
                                            onScheduleDateChanged:
                                                (pickedDate) {
                                                  setState(() {
                                                    updatedScheduleDate =
                                                        pickedDate;
                                                    moItem[0]['date_start'] =
                                                        DateFormat(
                                                          'yyyy-MM-dd',
                                                        ).format(pickedDate);
                                                  });
                                                },
                                          ),
                                        if (enableManufacturingDeadline)
                                          DetailRowWidget(
                                            label: 'End',
                                            value: _formatDate(
                                              moItem[0]['date_finished'],
                                            ),
                                            isEditable:
                                                moItem.isNotEmpty &&
                                                moItem[0]['state'] != 'done' &&
                                                moItem[0]['state'] != 'cancel',
                                            isEditing: editingField == 'End',
                                            moItem: moItem[0],
                                            billOfMaterial: billOfMaterial,
                                            products: products,
                                            users: users,
                                            onEditTapped: () {
                                              setState(
                                                () => editingField = 'End',
                                              );
                                            },
                                            onEndDateChanged: (pickedDate) {
                                              setState(() {
                                                updatedEndDate = pickedDate;
                                                moItem[0]['date_finished'] =
                                                    DateFormat(
                                                      'yyyy-MM-dd',
                                                    ).format(pickedDate);
                                              });
                                            },
                                          ),
                                        DetailRowWidget(
                                          label: 'Component Status',
                                          value:
                                              moItem[0]['components_availability'] !=
                                                  null
                                              ? (moItem[0]['components_availability']
                                                            .toString()
                                                            .toLowerCase() ==
                                                        'available'
                                                    ? 'Available'
                                                    : 'Not Available')
                                              : '-',
                                          valueColor: _getStatusColor(
                                            moItem[0]['components_availability']
                                                    ?.toString()
                                                    .toLowerCase() ??
                                                '',
                                          ),
                                          isEditable: false,
                                          isEditing: false,
                                          moItem: moItem[0],
                                          billOfMaterial: billOfMaterial,
                                          products: products,
                                          users: users,
                                        ),
                                        DetailRowWidget(
                                          label: 'Responsible',
                                          value: moItem[0]['user_id'] is List
                                              ? moItem[0]['user_id'][1]
                                              : '-',
                                          isEditable:
                                              moItem.isNotEmpty &&
                                              moItem[0]['state'] != 'done' &&
                                              moItem[0]['state'] != 'cancel',
                                          isEditing:
                                              editingField == 'Responsible',
                                          moItem: moItem[0],
                                          billOfMaterial: billOfMaterial,
                                          products: products,
                                          users: users,
                                          onEditTapped: () {
                                            setState(
                                              () =>
                                                  editingField = 'Responsible',
                                            );
                                          },
                                          onUserChanged: (value) {
                                            setState(() {
                                              updatedUser = value?['id'];
                                              moItem[0]['user_id'] = [
                                                value?['id'],
                                                value?['name'],
                                              ];
                                            });
                                          },
                                        ),
                                      ] else
                                        const Text(
                                          'No Manufacturing Order data available',
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: _SliverTabBarDelegate(
                              TabBar(
                                labelColor: isDark
                                    ? Colors.white
                                    : const Color(0xFFC03355),
                                unselectedLabelColor: Colors.grey,
                                indicatorColor: isDark
                                    ? Colors.white
                                    : const Color(0xFFC03355),
                                labelStyle: GoogleFonts.inter(
                                  fontWeight: FontWeight.w500,
                                ),
                                tabs: const [
                                  Tab(text: "Components"),
                                  Tab(text: "Work Orders"),
                                ],
                              ),
                            ),
                          ),
                        ],
                        body: TabBarView(
                          children: [
                            ProductTableWidget(
                              moveProducts: state.moveProducts,
                              isDraft:
                                  state.moItem.isNotEmpty &&
                                  state.moItem[0]['state'] == 'draft',
                              isDone:
                                  state.moItem.isNotEmpty &&
                                  state.moItem[0]['state'] == 'done',
                              isCancel:
                                  state.moItem.isNotEmpty &&
                                  state.moItem[0]['state'] == 'cancel',
                              products: state.products,
                              onProductTapped: (product, index) {
                                context.read<MoFormBloc>().add(
                                  UpdateEditingField('ProductLine'),
                                );
                              },
                              onAddProductLine: () {
                                context.read<MoFormBloc>().add(
                                  UpdateEditingField('AddProductLine'),
                                );
                              },
                              onConsumeUpdated: (productMoveId, picked) {
                                context.read<MoFormBloc>().add(
                                  UpdateConsume(productMoveId, picked),
                                );
                              },
                            ),
                            _workOrderTable(context.read<MoFormBloc>()),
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

  // @override
  // Widget build(BuildContext context) {
  //   final isDark = Theme.of(context).brightness == Brightness.dark;
  //
  //   return WillPopScope(
  //     onWillPop: () async {
  //       if (widget.refreshMo != null) await widget.refreshMo!();
  //       return true;
  //     },
  //     child: BlocProvider(
  //       create: (context) => MoFormBloc(
  //         context.read<MoFormService>(),
  //         context.read<SettingsStorageService>(),
  //       )..add(LoadMoFormData(int.parse(widget.moItem['id'].toString()))),
  //       child: BlocConsumer<MoFormBloc, MoFormState>(
  //         listener: (context, state) {
  //           if (state.errorMessage.isNotEmpty) {
  //             ScaffoldMessenger.of(context).showSnackBar(
  //               SnackBar(
  //                 backgroundColor: Colors.red,
  //                 content: Text(
  //                   state.errorMessage,
  //                   style: GoogleFonts.inter(
  //                     color: Colors.white,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //               ),
  //             );
  //           }
  //         },
  //         builder: (context, state) {
  //           final currentState = (state.moItem.isNotEmpty && state.moItem[0] != null && state.moItem[0]['state'] != null)
  //               ? state.moItem[0]['state'].toString().toUpperCase()
  //               : (widget.moItem.isNotEmpty && widget.moItem[0] != null && widget.moItem[0]['state'] != null
  //               ? widget.moItem[0]['state'].toString().toUpperCase()
  //               : 'DRAFT');
  //
  //
  //           return DefaultTabController(
  //             length: 2,
  //             child: Scaffold(
  //               appBar: AppBar(
  //                 leading: IconButton(
  //                   icon: Icon(
  //                     HugeIcons.strokeRoundedArrowLeft01,
  //                     color: isDark ? Colors.white : Colors.black,
  //                     size: 28,
  //                   ),
  //                   onPressed: () {
  //                     Navigator.of(context).pop();
  //                     if (widget.refreshMo != null) widget.refreshMo!();
  //                   },
  //                 ),
  //                 title: Text(
  //                   widget.moItem['name']?.toString() ?? 'Manufacturing Order',
  //                   style: GoogleFonts.inter(
  //                     color: isDark ? Colors.white : Colors.black,
  //                     fontWeight: FontWeight.w600,
  //                   ),
  //                 ),
  //                 actions: [
  //                   if (editingField != null)
  //                     IconButton(
  //                       icon: Icon(
  //                         Icons.save,
  //                         color: isDark ? Colors.white : Colors.black,
  //                       ),
  //                       tooltip: 'Save',
  //                       onPressed: () {
  //                         final updatedDetails = {
  //                           'product_id': updatedProduct ??
  //                               (state.moItem.isNotEmpty &&
  //                                   state.moItem[0]['product_id'] is List
  //                                   ? state.moItem[0]['product_id'][0]
  //                                   : null),
  //                           'bom_id': updatedBom ??
  //                               (state.moItem.isNotEmpty &&
  //                                   state.moItem[0]['bom_id'] is List
  //                                   ? state.moItem[0]['bom_id'][0]
  //                                   : null),
  //                           'user_id': updatedUser ??
  //                               (state.moItem.isNotEmpty &&
  //                                   state.moItem[0]['user_id'] is List
  //                                   ? state.moItem[0]['user_id'][0]
  //                                   : null),
  //                           'qty_produced':
  //                           updatedQty ?? state.moItem[0]['qty_produced'] ?? 0,
  //                           'date_start':
  //                           updatedScheduleDate ?? state.moItem[0]['date_start'],
  //                           'date_finished':
  //                           updatedEndDate ?? state.moItem[0]['date_finished'],
  //                         };
  //                         context.read<MoFormBloc>().add(
  //                           UpdateManufacturingDetails(
  //                             updatedDetails,
  //                             int.parse(widget.moItem[0]['id'].toString()),
  //                           ),
  //                         );
  //                         setState(() {
  //                           editingField = null;
  //                         });
  //                       },
  //                     ),
  //                 ],
  //               ),
  //               body: state.isLoading
  //                   ? const LoadingFormShimmer(itemCount: 6)
  //                   : errorMessage.isNotEmpty
  //                   ? Center(
  //                 child: Column(
  //                   mainAxisAlignment: MainAxisAlignment.center,
  //                   children: [
  //                     Text(
  //                       errorMessage,
  //                       style: GoogleFonts.inter(
  //                         color: Colors.red,
  //                         fontWeight: FontWeight.bold,
  //                       ),
  //                     ),
  //                     const SizedBox(height: 16),
  //                     ElevatedButton(
  //                       onPressed: () {
  //                         setState(() {
  //                           errorMessage = '';
  //                         });
  //                         _loadOnlineData();
  //                       },
  //                       child: Text(
  //                         'Retry',
  //                         style: GoogleFonts.inter(
  //                           color: Colors.white,
  //                           fontWeight: FontWeight.bold,
  //                         ),
  //                       ),
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: const Color(0xFFC03355),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               )
  //                   : NestedScrollView(
  //                 headerSliverBuilder: (context, innerBoxIsScrolled) => [
  //                   SliverToBoxAdapter(
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Container(
  //                           width: double.infinity,
  //                           padding: const EdgeInsets.all(16),
  //                           decoration: BoxDecoration(
  //                             color: isDark
  //                                 ? const Color(0xFF2A2A2A)
  //                                 : const Color(0xffF8FAFB),
  //                             border: Border(
  //                               bottom: BorderSide(
  //                                 color: isDark
  //                                     ? const Color(0xFF2A2A2A)
  //                                     : const Color(0xffF8FAFB),
  //                                 width: 0.5,
  //                               ),
  //                             ),
  //                           ),
  //                           child: (widget.moItem.isNotEmpty && widget.moItem[0]?['state'] != null)
  //                               ? _buildStatusIndicator(currentState)
  //                               : const Text('No status available'),
  //                         ),
  //                         const SizedBox(height: 16),
  //                         Padding(
  //                           padding: const EdgeInsets.all(8.0),
  //                           child: widget.moItem.isNotEmpty &&
  //                               state.moItem.isNotEmpty
  //                               ? SmartTabsWidget(
  //                             moItem: state.moItem,
  //                             unbuildOrders: state.unbuildOrders,
  //                             scrapProduct: state.scrapProduct,
  //                           )
  //                               : const Text('No tabs available'),
  //                         ),
  //                         const SizedBox(height: 16),
  //                         widget.moItem.isNotEmpty
  //                             ? ButtonsWidget()
  //                             : const SizedBox(),
  //                         const SizedBox(height: 8),
  //                         Padding(
  //                           padding: const EdgeInsets.all(16),
  //                           child: Column(
  //                             crossAxisAlignment:
  //                             CrossAxisAlignment.start,
  //                             children: [
  //                               if (widget.moItem.isNotEmpty) ...[
  //                                 DetailRowWidget(
  //                                   label: 'Product',
  //                                   value: (widget.moItem[0]?['product_id'] is List)
  //                                       ? (widget.moItem[0]?['product_id']?[1]?.toString() ?? '-')
  //                                       : '-',
  //                                   isEditable:
  //                                   widget.moItem.isNotEmpty &&
  //                                       widget.moItem[0]?['state'] !=
  //                                           'done' &&
  //                                       widget.moItem[0]?['state'] !=
  //                                           'cancel',
  //                                   isEditing:
  //                                   editingField == 'Product',
  //                                   moItem: (widget.moItem != null && widget.moItem!.isNotEmpty)
  //                                       ? (widget.moItem![0] as Map<String, dynamic>)
  //                                       : <String, dynamic>{},
  //                                   billOfMaterial: billOfMaterial,
  //                                   products: products,
  //                                   users: users,
  //                                   onEditTapped: () {
  //                                     setState(() {
  //                                       editingField = 'Product';
  //                                     });
  //                                   },
  //                                   onProductChanged: (value) {
  //                                     setState(() {
  //                                       updatedProduct = value?['id'];
  //                                       widget.moItem[0]?['product_id'] = [
  //                                         value?['id'],
  //                                         value?['name'],
  //                                       ];
  //                                     });
  //                                   },
  //                                 ),
  //                                 // Repeat similar null-safety fixes for other DetailRowWidget items...
  //                               ] else
  //                                 const Text(
  //                                   'No Manufacturing Order data available',
  //                                 ),
  //                             ],
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                   SliverPersistentHeader(
  //                     pinned: true,
  //                     delegate: _SliverTabBarDelegate(
  //                       TabBar(
  //                         labelColor: isDark
  //                             ? Colors.white
  //                             : const Color(0xFFC03355),
  //                         unselectedLabelColor: Colors.grey,
  //                         indicatorColor: isDark
  //                             ? Colors.white
  //                             : const Color(0xFFC03355),
  //                         labelStyle: GoogleFonts.inter(
  //                           fontWeight: FontWeight.w500,
  //                         ),
  //                         tabs: const [
  //                           Tab(text: "Components"),
  //                           Tab(text: "Work Orders"),
  //                         ],
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //                 body: TabBarView(
  //                   children: [
  //                     ProductTableWidget(
  //                       moveProducts: state.moveProducts,
  //                       isDraft: state.moItem.isNotEmpty &&
  //                           state.moItem[0]['state'] == 'draft',
  //                       isDone: state.moItem.isNotEmpty &&
  //                           state.moItem[0]['state'] == 'done',
  //                       isCancel: state.moItem.isNotEmpty &&
  //                           state.moItem[0]['state'] == 'cancel',
  //                       products: state.products,
  //                       onProductTapped: (product, index) {
  //                         context
  //                             .read<MoFormBloc>()
  //                             .add(UpdateEditingField('ProductLine'));
  //                       },
  //                       onAddProductLine: () {
  //                         context
  //                             .read<MoFormBloc>()
  //                             .add(UpdateEditingField('AddProductLine'));
  //                       },
  //                       onConsumeUpdated: (productMoveId, picked) {
  //                         context
  //                             .read<MoFormBloc>()
  //                             .add(UpdateConsume(productMoveId, picked));
  //                       },
  //                     ),
  //                     _workOrderTable(context.read<MoFormBloc>()),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           );
  //         },
  //       ),
  //     ),
  //   );
  // }

  void _showAddWorkOrderDialog(BuildContext parentContext, bloc) {
    TextEditingController expectedDurationController = TextEditingController(
      text: "00:00",
    );
    TextEditingController realDurationController = TextEditingController(
      text: "00:00",
    );
    String operation = '';
    int? selectedWorkCenter;
    String expectedDuration = "00:00";
    String realDuration = "00:00";
    final _formKey = GlobalKey<FormState>();

    showDialog(
      context: parentContext,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Add Work Order',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              // IconButton(
              //   icon: const Icon(Icons.close, color: Color(0xFFBB2649)),
              //   onPressed: () => Navigator.of(context).pop(),
              // ),
            ],
          ),
          content: Container(
            height: MediaQuery.of(context).size.height * 0.45,
            width: MediaQuery.of(context).size.width * 0.95,
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      errorMessage,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        labelText: 'Operation',
                        labelStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w500,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Operation is required'
                          : null,
                      onChanged: (value) {
                        operation = value;
                      },
                    ),
                    const SizedBox(height: 10),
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
                      validator: (value) =>
                          value == null ? 'Please select a Work Center' : null,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Product: ',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: moItem[0]['product_id'][1],
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Quantity: ',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: moItem[0]['product_qty'].toString(),
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.normal,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: expectedDurationController,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        labelText: 'Expected Duration',
                        labelStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w500,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.datetime,
                      onChanged: (value) => expectedDuration = value,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: realDurationController,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        labelText: 'Real Duration',
                        labelStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w500,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.datetime,
                      onChanged: (value) => realDuration = value,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Status:  ',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Ready',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC03355),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState?.validate() ?? false) {
                        final expectedDurationHours = parseDurationToHours(
                          expectedDuration,
                        );
                        final realDurationHours = parseDurationToHours(
                          realDuration,
                        );

                        final updatedDetails = {
                          'name': operation,
                          'workcenter_id': selectedWorkCenter,
                          'duration_expected': expectedDurationHours,
                          'duration': realDurationHours,
                          'production_id': widget.moItem['id'],
                          'product_uom_id': moItem[0]['product_uom_id'][0],
                        };

                        final moFormService = MoFormService();
                        await moFormService.initializeClient();
                        final success = await moFormService
                            .updateWorkOrderDetails(updatedDetails);
                        print("successsuccesssuccess$success");
                        if (success) {
                          bloc.add(LoadMoFormData(widget.moItem['id']));

                          Navigator.of(context).pop();
                        } else {
                          setState(() {
                            errorMessage =
                                "You cannot create cyclic dependency";
                          });
                          Navigator.of(context).pop();
                          _showAddWorkOrderDialog(context, bloc);
                        }
                      }
                    },
                    child: Text(
                      'Add',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  double parseDurationToHours(String durationString) {
    try {
      final parts = durationString.split(':');
      final hours = int.parse(parts[0]);
      final minutes = int.parse(parts[1]);
      return hours + (minutes / 60);
    } catch (e) {
      print('Error parsing duration: $e');
      return 0.0;
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    } else if (minutes > 0) {
      return '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    } else {
      return '00:${seconds.toString().padLeft(2, '0')}';
    }
  }

  Duration _parseFormattedDuration(String formatted) {
    final parts = formatted.split(':').map(int.parse).toList();

    if (parts.length == 3) {
      return Duration(hours: parts[0], minutes: parts[1], seconds: parts[2]);
    } else if (parts.length == 2) {
      return Duration(minutes: parts[0], seconds: parts[1]);
    } else {
      return Duration.zero;
    }
  }

  Widget _workOrderTable(MoFormBloc bloc) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        if (moItem != null &&
            moItem.isNotEmpty &&
            moItem[0]['state'] != 'done' &&
            moItem[0]['state'] != 'cancel') ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      errorMessage = '';
                    });
                    _showAddWorkOrderDialog(context, bloc);
                  },
                  icon: const Icon(Icons.add, size: 20, color: Colors.white),
                  label: Text(
                    'Add',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark
                        ? const Color(0xFF2A2A2A)
                        : Color(0xFFC03355),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        Expanded(
          child: workOrders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.work_off_outlined,
                        color: isDark ? Colors.white : Color(0xFFC03355),
                        size: 80,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No Work Orders available',
                        style: GoogleFonts.inter(
                          color: isDark ? Colors.white : Color(0xFFC03355),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: workOrders.length,
                  itemBuilder: (context, index) {
                    final workOrder = workOrders[index];
                    final operationName = workOrder.operation.toString();
                    final workCenter = workOrder.workCenterId?[1] ?? '-';
                    final expectedDuration = workOrder.formattedExpectedDuration
                        .toString();
                    final isRunning = _timerService.isWorkOrderRunning(
                      workOrder.id,
                    );
                    String realDuration;

                    if (isRunning) {
                      final totalDuration = _timerService
                          .getDurationForWorkOrder(workOrder.id);
                      final baseDuration = _timerService.getBaseDuration(
                        workOrder.id,
                      );
                      realDuration = _formatDuration(totalDuration);
                    } else {
                      realDuration = workOrder.formattedDuration;
                    }
                    final status = workOrder.state ?? '-';

                    String statusText = '';
                    Color statusColor = Colors.grey;

                    switch (status.toLowerCase()) {
                      case 'pending':
                        statusText = 'Waiting for another WO';
                        statusColor = Colors.teal;
                        break;
                      case 'waiting':
                        statusText = 'Waiting for Components';
                        statusColor = Colors.amber;
                        break;
                      case 'ready':
                        statusText = 'Ready';
                        statusColor = Colors.blue;
                        break;
                      case 'progress':
                        statusText = 'In Progress';
                        statusColor = Colors.orange;
                        break;
                      case 'done':
                        statusText = 'Finished';
                        statusColor = Colors.green;
                        break;
                      case 'cancel':
                        statusText = 'Cancelled';
                        statusColor = Colors.redAccent;
                        break;
                      default:
                        statusText = status.toUpperCase();
                        statusColor = Colors.grey;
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
                                    "Operation: $operationName",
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
                                    statusText,
                                    style: GoogleFonts.inter(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Work Center: $workCenter",
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Expected Duration: $expectedDuration",
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "Real Duration:",
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    realDuration,
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (status.toLowerCase() != 'done') ...[
                                  if (!isRunning) ...[
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        await _handleStartWorkOrder(workOrder);
                                      },
                                      icon: const Icon(
                                        Icons.play_arrow,
                                        size: 18,
                                      ),
                                      label: Text(
                                        'Start',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ] else ...[
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        await _handlePauseWorkOrder(workOrder);
                                      },
                                      icon: const Icon(Icons.pause, size: 18),
                                      label: Text(
                                        'Pause',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.orange,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        await _handleStopWorkOrder(workOrder);
                                      },
                                      icon: const Icon(Icons.stop, size: 18),
                                      label: Text(
                                        'Done',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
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

  Duration _parseDurationFromBackend(String formattedDuration) {
    try {
      if (formattedDuration.contains(':')) {
        final parts = formattedDuration.split(':');

        if (parts.length == 3) {
          final hours = int.parse(parts[0]);
          final minutes = int.parse(parts[1]);
          final seconds = int.parse(parts[2]);
          return Duration(hours: hours, minutes: minutes, seconds: seconds);
        } else if (parts.length == 2) {
          final minutes = int.parse(parts[0]);
          final seconds = int.parse(parts[1]);
          return Duration(minutes: minutes, seconds: seconds);
        }
      } else {
        final number = double.tryParse(formattedDuration);
        if (number != null) {
          return Duration(minutes: number.round());
        }
      }
      return Duration.zero;
    } catch (e) {
      print('Error parsing duration "$formattedDuration": $e');
      return Duration.zero;
    }
  }

  Future<void> _handleStartWorkOrder(MoWorkOrder workOrder) async {
    try {
      final odooMoService = MoFormService();
      await odooMoService.initializeClient();
      final moId = int.parse(widget.moItem['id'].toString());
      final backendDuration = _parseDurationFromBackend(
        workOrder.formattedDuration,
      );
      print(
        'Backend duration for work order ${workOrder.id}: $backendDuration',
      );
      final success = await odooMoService.startWorkOrder(moId, workOrder.id);

      if (success) {
        await _timerService.startWorkOrder(
          workOrder.id,
          baseDuration: backendDuration,
        );

        await _refreshWorkOrders();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to start work order'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error starting work order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _handlePauseWorkOrder(MoWorkOrder workOrder) async {
    try {
      final odooMoService = MoFormService();
      await odooMoService.initializeClient();
      final moId = int.parse(widget.moItem['id'].toString());

      await odooMoService.pauseWorkOrder(moId, workOrder.id);

      await _timerService.stopWorkOrder(workOrder.id);

      await _refreshWorkOrders();
    } catch (e) {
      print('Error pausing work order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _handleStopWorkOrder(MoWorkOrder workOrder) async {
    try {
      final odooMoService = MoFormService();
      await odooMoService.initializeClient();
      final moId = int.parse(widget.moItem['id'].toString());

      await odooMoService.stopWorkOrder(moId, workOrder.id);

      await _timerService.stopWorkOrder(workOrder.id);

      await _refreshWorkOrders();
    } catch (e) {
      print('Error stopping work order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '-';
    final rawDate = dateString;
    DateTime parsedDate = DateTime.parse("${rawDate}Z").toLocal();
    String formattedDate = DateFormat('MM/dd/yyyy HH:mm:ss').format(parsedDate);

    return formattedDate;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "not available":
        return Colors.red;
      case "available":
        return Colors.green;
      default:
        return Colors.black54;
    }
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverTabBarDelegate(this._tabBar);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) => false;
}
