import 'dart:convert';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:odoo_manufacturing_app/MO/pages/MoList/pages/create_mo_page.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:intl/intl.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../Dashboard/widgets/motion_provider.dart';
import '../../../../LoginPage/services/storage_service.dart';
import '../../../services/manufacturing_order_service.dart';
import '../../../widgets/easy_filter.dart';
import '../../../widgets/mo_views.dart';
import '../../../widgets/search_filter_bar.dart';
import '../../../widgets/shimmer_loading.dart';
import '../../MoForm/models/user_model.dart';
import '../../MoForm/pages/mo_form_view_page.dart';
import '../bloc/mo_graph_event.dart';
import '../bloc/mo_list_bloc.dart';
import '../bloc/mo_list_event.dart';
import '../bloc/mo_list_state.dart';
import '../service/mo_list_service.dart';
import '../widgets/appointment_bottom_sheet.dart';

class MOListPage extends StatelessWidget {
  const MOListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final _service = ManufacturingOrderService();
    return BlocProvider(
      create: (_) => MOListBloc(_service)..add(const FetchMOList()),
      child: const MOListView(),
    );
  }
}

class MOListView extends StatefulWidget {
  const MOListView({super.key});

  @override
  State<MOListView> createState() => MOListViewState();
}

class MOListViewState extends State<MOListView> {
  final TextEditingController _searchController = TextEditingController();
  DateTime? selectedScheduleDate;
  DateTime? selectedEndDate;
  bool _isFilterApplied = false;
  late StorageService storageService;
  late MoListService moService;
  String? selectedStatus;
  String? selectedView = "list";
  late ScrollController _scrollController;
  int _currentPage = 0;
  final int _itemsPerPage = 10;
  bool _isLoadingMore = false;
  final ManufacturingOrderService _odooService = ManufacturingOrderService();
  List<Appointment> _appointments = [];
  List<dynamic> graph = [];
  ChartType _chartType = ChartType.bar;
  Map<int, num> monthQty = {};
  String _selectedFilter = 'qty_produced';
  String errorMessage = '';
  List<dynamic> activityTypes = [];
  int? selectedActivityType;
  String? selectedActivityTypeName;
  List<UserModel> users = [];
  int? selectedUser;
  String? selectedUserName;
  DateTime? selectedDueDate;
  TextEditingController summaryController = TextEditingController();
  TextEditingController noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    storageService = StorageService();
    moService = MoListService();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    loadCalendarMo();
    loadActivityData();
  }

  @override
  void dispose() {
    summaryController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> loadActivityData() async {
    await moService.initializeClient();
    final result = await moService.loadActivityType();
    final userResult = await moService.loadUsers();
    setState(() {
      activityTypes = result;
      users = userResult;
    });
  }

  Future<void> applyCalendarFilter(
    String searchTerm,
    DateTime? startDate,
    DateTime? endDate,
  ) async {
    await _odooService.initializeClient();
    print("ddddddddddddddddddddddddsssssssssssssssss");

    final manufacturingOrders = await _odooService.fetchManufacturingOrders(
      0,
      0,
      searchTerm: searchTerm,
      scheduledDate: startDate,
      endDate: endDate,
      status: selectedStatus ?? '',
    );

    _appointments = manufacturingOrders
        .where(
          (mo) =>
              mo['date_start'] != null &&
              mo['date_start'].toString().isNotEmpty,
        )
        .map((mo) {
          final rawStartDate = mo['date_start'];
          print("rawStartDaterawStartDate${rawStartDate}");
          DateTime parsedStartDate = DateTime.parse(
            "${rawStartDate}Z",
          ).toLocal();

          final rawEndDate = mo['date_finished'];
          DateTime parsedEndDate = DateTime.parse("${rawEndDate}Z").toLocal();

          return Appointment(
            startTime: parsedStartDate,
            endTime: parsedEndDate,
            subject: mo['name'] ?? 'MO',
            notes: jsonEncode(mo),
            color: const Color(0xFFC03355),
          );
        })
        .toList();
    print("234567890${_appointments.length}");
    graph = await manufacturingOrders;
    computeMonthlyQty(graph, _selectedFilter);
    setState(() {});
  }

  Future<void> loadCalendarMo() async {
    print("ssssssssllllllllllsssss");
    await _odooService.initializeClient();
    final manufacturingOrders = await _odooService.fetchManufacturingOrders(
      0,
      0,
      searchTerm: '',
      scheduledDate: null,
      endDate: null,
      status: '',
    );

    _appointments = manufacturingOrders
        .where(
          (mo) =>
              mo['date_start'] != null &&
              mo['date_start'].toString().isNotEmpty,
        )
        .map<Appointment>((mo) {
          print("mo['date_start']${mo['date_start']}");
          final rawStartDate = mo['date_start'];
          DateTime parsedStartDate = DateTime.parse(
            "${rawStartDate}Z",
          ).toLocal();

          final rawEndDate = mo['date_finished'];
          DateTime parsedEndDate = DateTime.parse("${rawEndDate}Z").toLocal();

          return Appointment(
            startTime: parsedStartDate,
            endTime: parsedEndDate,
            subject: mo['name'] ?? 'MO',
            notes: jsonEncode(mo),
            color: const Color(0xFFC03355),
          );
        })
        .toList();

    graph = await manufacturingOrders;
    computeMonthlyQty(graph, _selectedFilter);

    setState(() {});
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 100 &&
        !_isLoadingMore) {
      print("fffffffffffffffffffffff");
      _loadMore();
    }
  }

  void _loadMore() {
    _isLoadingMore = true;
    _currentPage++;
    context.read<MOListBloc>().add(
      FetchMOList(
        page: _currentPage,
        itemsPerPage: _itemsPerPage,
        searchTerm: _searchController.text,
        scheduledDate: selectedScheduleDate,
        endDate: selectedEndDate,
        status: selectedStatus,
      ),
    );
    Future.delayed(const Duration(seconds: 1), () {
      _isLoadingMore = false;
    });
  }

  String _getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case "draft":
        return "Draft";
      case "confirmed":
        return "Confirmed";
      case "done":
        return "Done";
      case "progress":
        return "In Progress";
      case "to_close":
        return "To Close";
      case "cancel":
        return "Cancel";
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "confirmed":
        return Colors.purple;
      case "draft":
        return Colors.black;
      case "progress":
        return Colors.blue;
      case "done":
        return Colors.green;
      case "to_close":
        return Colors.orange;
      case "cancel":
        return Colors.red;
      default:
        return Colors.black54;
    }
  }

  Future<void> refreshMo() async {
    print("ppppppppppppp");
    context.read<MOListBloc>().add(const FetchMOList());
  }

  List<Map<String, dynamic>> get moItemsFromAppointments {
    return _appointments.map((appointment) {
      if (appointment.notes != null) {
        return Map<String, dynamic>.from(jsonDecode(appointment.notes!));
      }
      return <String, dynamic>{};
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    return Column(
      children: [
        SearchFilterBar(
          searchController: _searchController,
          selectedScheduleDate: selectedScheduleDate,
          selectedEndDate: selectedEndDate,
          isFilterApplied: _isFilterApplied,
          selectedView: selectedView ?? '',
          onClearFilter: () {
            _searchController.clear();
            selectedScheduleDate = null;
            selectedEndDate = null;
            _isFilterApplied = false;
            applyCalendarFilter('', null, null);
            context.read<MOListBloc>().add(
              FetchMOList(
                searchTerm: _searchController.text,
                status: selectedStatus,
              ),
            );

            setState(() {});
          },
          onFilterApplied:
              (modalScheduledDate, modalEndDate, applied, searchTerm) {
                setState(() {
                  selectedScheduleDate = modalScheduledDate;
                  selectedEndDate = modalEndDate;
                  _isFilterApplied = applied;
                });
                applyCalendarFilter(
                  searchTerm,
                  modalScheduledDate,
                  modalEndDate,
                );
              },
        ),
        EasyFilterBar(
          selectedStatus: selectedStatus,
          onSelected: (status) {
            setState(() {
              selectedStatus = status;
            });
            applyCalendarFilter(
              _searchController.text,
              selectedScheduleDate,
              selectedEndDate,
            );
            context.read<MOListBloc>().add(
              FetchMOList(
                searchTerm: _searchController.text,
                scheduledDate: selectedScheduleDate,
                endDate: selectedEndDate,
                status: status,
              ),
            );
          },
        ),
        MoViews(
          onSelected: (view) {
            setState(() {
              selectedView = view;
            });
            debugPrint("Selected View: $view");
          },
        ),
        Expanded(
          child: BlocBuilder<MOListBloc, MOListState>(
            builder: (context, state) {
              if (state is MOListLoading)
                return const ManufacturingOrderShimmer();
              if (state is MOListError)
                return Center(child: Text(state.message));
              if (state is MOListLoaded) {
                final tz = state.userTz;
                if (state.moItems.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.precision_manufacturing,
                          color: isDark ? Colors.white : Color(0xFFC03355),
                          size: 80,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "No Manufacturing Order Available",
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            color: isDark ? Colors.white : Color(0xFFC03355),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (selectedView == "list") {
                  return Column(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            ListView.builder(
                              controller: _scrollController,

                              itemCount: state.moItems.length,
                              itemBuilder: (context, index) {
                                final item = state.moItems[index];
                                print(
                                  "item['state']item['state']${item['state']}",
                                );

                                DateTime? startDate;
                                if (item['date_start'] != null) {
                                  startDate = DateTime.tryParse(
                                    item['date_start'],
                                  );
                                }
                                String daysAgoText = '';
                                if (startDate != null) {
                                  final difference = DateTime.now()
                                      .difference(startDate)
                                      .inDays;
                                  if (difference == 0) {
                                    daysAgoText = 'Today';
                                  } else if (difference == 1) {
                                    daysAgoText = '1 day ago';
                                  } else {
                                    daysAgoText = '$difference days ago';
                                  }
                                }

                                final statusLabel = _getStatusLabel(
                                  item['state'] ?? '',
                                );
                                final statusColor = _getStatusColor(
                                  item['state'] ?? '',
                                );

                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    title: Text(
                                      item['name'] ?? 'Unnamed',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : Color(0xFFC03355),
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (item['product_id'] != null)
                                          Text(
                                            'Product: ${item['product_id'][1]}',
                                            softWrap: true,
                                            overflow: TextOverflow.visible,
                                            style: GoogleFonts.inter(
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                      ],
                                    ),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Color(0xFF2A2A2A)
                                            : statusColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        statusLabel,
                                        style: GoogleFonts.inter(
                                          color: isDark
                                              ? Colors.white
                                              : statusColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    onTap: () {
                                      // Navigator.push(
                                      //   context,
                                      //   MaterialPageRoute(
                                      //     builder: (_) => MOFormViewPage(
                                      //       moItem: item,
                                      //       refreshMo: refreshMo,
                                      //     ),
                                      //   ),
                                      // );
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => MOFormViewPage(
                                                moItem: item,
                                                refreshMo: refreshMo,
                                              ),
                                          transitionDuration:
                                              motionProvider.reduceMotion
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 300,
                                                ),
                                          reverseTransitionDuration:
                                              motionProvider.reduceMotion
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 300,
                                                ),
                                          transitionsBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                                child,
                                              ) {
                                                if (motionProvider.reduceMotion)
                                                  return child;
                                                return FadeTransition(
                                                  opacity: animation,
                                                  child: child,
                                                );
                                              },
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                            Positioned(
                              bottom: 16,
                              right: 16,
                              child: FloatingActionButton(
                                onPressed: () {
                                  // Navigator.of(context)
                                  //     .push(
                                  //       MaterialPageRoute(
                                  //         builder: (context) =>
                                  //             const CreateMOViewPage(),
                                  //       ),
                                  //     )
                                  //     .then((result) {
                                  //       if (result == true) {
                                  //         ScaffoldMessenger.of(
                                  //           context,
                                  //         ).showSnackBar(
                                  //           SnackBar(
                                  //             backgroundColor: Colors.green,
                                  //             content: Text(
                                  //               'Manufacturing Order created successfully!',
                                  //               style: GoogleFonts.manrope(
                                  //                 color: Colors.white,
                                  //               ),
                                  //             ),
                                  //           ),
                                  //         );
                                  //       }
                                  //     });
                                  Navigator.of(context)
                                      .push(
                                        PageRouteBuilder(
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => const CreateMOViewPage(),
                                          transitionDuration:
                                              motionProvider.reduceMotion
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 300,
                                                ),
                                          reverseTransitionDuration:
                                              motionProvider.reduceMotion
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 300,
                                                ),
                                          transitionsBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                                child,
                                              ) {
                                                if (motionProvider.reduceMotion)
                                                  return child;
                                                return FadeTransition(
                                                  opacity: animation,
                                                  child: child,
                                                );
                                              },
                                        ),
                                      )
                                      .then((result) {
                                        if (result == true) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              backgroundColor: Colors.green,
                                              content: Text(
                                                'Manufacturing Order created successfully!',
                                                style: GoogleFonts.inter(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                      });
                                },
                                backgroundColor: isDark
                                    ? Colors.white
                                    : Color(0xFFC03355),
                                child: Stack(
                                  alignment: Alignment.topRight,
                                  clipBehavior: Clip.none,
                                  children: [
                                    Icon(
                                      FontAwesomeIcons.gears,
                                      // represents factory
                                      size: 30,
                                      color: isDark
                                          ? Colors.black
                                          : Colors.white,
                                    ),
                                    Positioned(
                                      top: -4,
                                      right: -4,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? Colors.white
                                              : Colors.redAccent,
                                          // optional background for contrast
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFFB5314E),
                                            // elegant border color
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 2,
                                              offset: const Offset(1, 1),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          FontAwesomeIcons.plus,
                                          size: 14,
                                          color: isDark
                                              ? Colors.black
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                tooltip: 'Add Manufacturing Order',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                if (selectedView == "kanban") {
                  return Column(
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            SingleChildScrollView(
                              controller: _scrollController,
                              scrollDirection: Axis.vertical,

                              child: Column(
                                children: state.moItems.map<Widget>((item) {
                                  print(
                                    "swderfgtyhujiiiiiiiiiiiiiiiiiii${item['date_start']}",
                                  );
                                  final rawDate = item['date_start'];
                                  DateTime parsedDate = DateTime.parse(
                                    "${rawDate}Z",
                                  ).toLocal();
                                  String formattedDate = DateFormat(
                                    'MM/dd/yyyy HH:mm:ss',
                                  ).format(parsedDate);

                                  print("Converted Local Date: $formattedDate");
                                  String startDate = formattedDate;

                                  final status = item['state'] ?? "Unknown";
                                  final color = _getStatusColor(status);
                                  final statusLabel = _getStatusLabel(status);

                                  return InkWell(
                                    onTap: () {
                                      // Navigator.push(
                                      //   context,
                                      //   MaterialPageRoute(
                                      //     builder: (_) => MOFormViewPage(
                                      //       moItem: item,
                                      //       refreshMo: refreshMo,
                                      //     ),
                                      //   ),
                                      // );
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => MOFormViewPage(
                                                moItem: item,
                                                refreshMo: refreshMo,
                                              ),
                                          transitionDuration:
                                              motionProvider.reduceMotion
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 300,
                                                ),
                                          reverseTransitionDuration:
                                              motionProvider.reduceMotion
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 300,
                                                ),
                                          transitionsBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                                child,
                                              ) {
                                                if (motionProvider.reduceMotion)
                                                  return child;
                                                return FadeTransition(
                                                  opacity: animation,
                                                  child: child,
                                                );
                                              },
                                        ),
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF2A2A2A)
                                            : color.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isDark
                                              ? const Color(0xFF2A2A2A)
                                              : color.withOpacity(0.3),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  item['product_id'][1] ??
                                                      'Unnamed',
                                                  style: GoogleFonts.inter(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                    color: isDark
                                                        ? Colors.white
                                                        : Color(0xFFC03355),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                "${item['product_qty'] ?? '0'} Units",
                                                style: GoogleFonts.inter(
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    "${item['name'] ?? ''}   ${startDate ?? ''}",
                                                    style: GoogleFonts.inter(
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isDark
                                                    ? const Color(0xFF1B1A1A)
                                                    : color,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                statusLabel,
                                                style: GoogleFonts.inter(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            Positioned(
                              bottom: 16,
                              right: 16,
                              child: FloatingActionButton(
                                onPressed: () {
                                  Navigator.of(context)
                                      .push(
                                        PageRouteBuilder(
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => const CreateMOViewPage(),
                                          transitionDuration:
                                              motionProvider.reduceMotion
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 300,
                                                ),
                                          reverseTransitionDuration:
                                              motionProvider.reduceMotion
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 300,
                                                ),
                                          transitionsBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                                child,
                                              ) {
                                                if (motionProvider.reduceMotion)
                                                  return child;
                                                return FadeTransition(
                                                  opacity: animation,
                                                  child: child,
                                                );
                                              },
                                        ),
                                      )
                                      .then((result) {
                                        if (result == true) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              backgroundColor: Colors.green,
                                              content: Text(
                                                'Manufacturing Order created successfully!',
                                                style: GoogleFonts.inter(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                      });
                                  // Navigator.of(context)
                                  //     .push(
                                  //       MaterialPageRoute(
                                  //         builder: (context) =>
                                  //             const CreateMOViewPage(),
                                  //       ),
                                  //     )
                                  //     .then((result) {
                                  //       if (result == true) {
                                  //         ScaffoldMessenger.of(
                                  //           context,
                                  //         ).showSnackBar(
                                  //           SnackBar(
                                  //             backgroundColor: Colors.green,
                                  //             content: Text(
                                  //               'Manufacturing Order created successfully!',
                                  //               style: GoogleFonts.manrope(
                                  //                 color: Colors.white,
                                  //               ),
                                  //             ),
                                  //           ),
                                  //         );
                                  //       }
                                  //     });
                                },
                                backgroundColor: isDark
                                    ? Colors.white
                                    : Color(0xFFC03355),
                                child: Stack(
                                  alignment: Alignment.topRight,
                                  clipBehavior: Clip.none,
                                  children: [
                                    Icon(
                                      FontAwesomeIcons.gears,
                                      // represents factory
                                      size: 30,
                                      color: isDark
                                          ? Colors.black
                                          : Colors.white,
                                    ),
                                    Positioned(
                                      top: -4,
                                      right: -4,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? Colors.white
                                              : Colors.redAccent,
                                          // optional background for contrast
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFFB5314E),
                                            // elegant border color
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 2,
                                              offset: const Offset(1, 1),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          FontAwesomeIcons.plus,
                                          size: 14,
                                          color: isDark
                                              ? Colors.black
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                tooltip: 'Add Manufacturing Order',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                if (selectedView == "calendar") {
                  print("sssssssssssssssssssssssssss");
                  print("$_appointments/dddddddddddddddddddddddddddd");
                  return SfCalendar(
                    view: CalendarView.month,
                    dataSource: MODataSource(_appointments),
                    monthViewSettings: MonthViewSettings(
                      showAgenda: true,
                      appointmentDisplayMode: MonthAppointmentDisplayMode.none,
                    ),
                    monthCellBuilder:
                        (BuildContext context, MonthCellDetails details) {
                          final date = details.date;
                          bool isInRange = false;
                          bool isStart = false;
                          bool isEnd = false;
                          for (final appointment in _appointments) {
                            if (!date.isBefore(appointment.startTime) &&
                                !date.isAfter(appointment.endTime)) {
                              isInRange = true;
                              if (date.day == appointment.startTime.day &&
                                  date.month == appointment.startTime.month &&
                                  date.year == appointment.startTime.year) {
                                isStart = true;
                              }
                              if (date.day == appointment.endTime.day &&
                                  date.month == appointment.endTime.month &&
                                  date.year == appointment.endTime.year) {
                                isEnd = true;
                              }

                              break;
                            }
                          }

                          int count = _appointments
                              .where(
                                (appointment) =>
                                    appointment.startTime.year == date.year &&
                                    appointment.startTime.month == date.month &&
                                    appointment.startTime.day == date.day,
                              )
                              .length;

                          return Container(
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF2A2A2A)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDark
                                    ? Colors.grey[700]!
                                    : Colors.grey.shade300,
                              ),
                              boxShadow: [
                                if (!isDark)
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                if (isInRange)
                                  Align(
                                    alignment: Alignment.center,
                                    child: Container(
                                      margin: EdgeInsets.only(
                                        left: isStart ? 12 : 0,
                                        right: isEnd ? 12 : 0,
                                      ),
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.white12
                                            : const Color(
                                          0xFFC03355,
                                              ).withOpacity(0.6),
                                        borderRadius: BorderRadius.horizontal(
                                          left: Radius.circular(
                                            isStart ? 6 : 0,
                                          ),
                                          right: Radius.circular(isEnd ? 6 : 0),
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  top: 6,
                                  left: 6,
                                  child: Text(
                                    date.day.toString(),
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.black87,
                                    ),
                                  ),
                                ),
                                if (count > 0)
                                  Positioned(
                                    bottom: 4,
                                    right: 4,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? Colors.white54.withOpacity(0.2)
                                            : const Color(
                                          0xFFC03355,
                                              ).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        "$count MO",
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? Colors.white60
                                              : const Color(0xFFC03355),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                    onTap: (details) {
                      if (details.targetElement ==
                              CalendarElement.appointment &&
                          details.appointments != null &&
                          details.appointments!.isNotEmpty) {
                        final appointment =
                            details.appointments!.first as Appointment;

                        final item = appointment.notes != null
                            ? Map<String, dynamic>.from(
                                jsonDecode(appointment.notes!),
                              )
                            : <String, dynamic>{};

                        showModalBottomSheet(
                          context: context,
                          backgroundColor: isDark
                              ? const Color(0xFF1F1F1F)
                              : Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (_) => AppointmentBottomSheet(
                            appointment: appointment,
                            item: item,
                            onEdit: () {
                              Navigator.pop(context);
                              // Navigator.push(
                              //   context,
                              //   MaterialPageRoute(
                              //     builder: (_) => MOFormViewPage(moItem: item),
                              //   ),
                              // );
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => MOFormViewPage(moItem: item),
                                  transitionDuration:
                                      motionProvider.reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 300),
                                  reverseTransitionDuration:
                                      motionProvider.reduceMotion
                                      ? Duration.zero
                                      : const Duration(milliseconds: 300),
                                  transitionsBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                        child,
                                      ) {
                                        if (motionProvider.reduceMotion)
                                          return child;
                                        return FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        );
                                      },
                                ),
                              );
                            },
                          ),
                        );
                      }
                    },
                  );
                }

                if (selectedView == "graph") {
                  final maxValue = monthQty.values.isEmpty
                      ? 10
                      : monthQty.values.reduce((a, b) => a > b ? a : b);

                  final stepSize = (maxValue <= 5)
                      ? 1
                      : (maxValue <= 10)
                      ? 2
                      : (maxValue <= 50)
                      ? 5
                      : 10;

                  final roundedMaxY = ((maxValue / stepSize).ceil()) * stepSize;

                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2A2A2A)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              if (!isDark)
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 1,
                                  blurRadius: 2,
                                  offset: const Offset(0, 1),
                                ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              PopupMenuButton<String>(
                                onSelected: (filter) {
                                  setState(() {
                                    _selectedFilter = filter;
                                    computeMonthlyQty(graph, _selectedFilter);
                                  });
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'product_uom_qty',
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Product Quantity',
                                          style: GoogleFonts.inter(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (_selectedFilter ==
                                            'product_uom_qty')
                                          Icon(
                                            Icons.check_circle_outline,
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFFC03355),
                                          ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'qty_produced',
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Quantity Produced',
                                          style: GoogleFonts.inter(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (_selectedFilter == 'qty_produced')
                                          Icon(
                                            Icons.check_circle_outline,
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFFC03355),
                                          ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'product_qty',
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Quantity To Produce',
                                          style: GoogleFonts.inter(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (_selectedFilter == 'product_qty')
                                          Icon(
                                            Icons.check_circle_outline,
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFFC03355),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                                child: Icon(
                                  Icons.tune,
                                  color: isDark
                                      ? Colors.white70
                                      : const Color(0xFFC03355),
                                ),
                              ),
                              Row(
                                children: [
                                  _buildChartTypeButton(
                                    icon: Icons.bar_chart,
                                    type: ChartType.bar,
                                    isDark: isDark,
                                  ),
                                  _buildChartTypeButton(
                                    icon: Icons.pie_chart,
                                    type: ChartType.pie,
                                    isDark: isDark,
                                  ),
                                  _buildChartTypeButton(
                                    icon: Icons.show_chart,
                                    type: ChartType.line,
                                    isDark: isDark,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),
                        Text(
                          _selectedFilter == 'product_uom_qty'
                              ? 'Product Quantity'
                              : _selectedFilter == 'qty_produced'
                              ? 'Quantity Produced'
                              : 'Quantity To Produce',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 8),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF2A2A2A)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                if (!isDark)
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 2,
                                    offset: const Offset(0, 1),
                                  ),
                              ],
                            ),
                            padding: const EdgeInsets.all(12),
                            child: _buildChart(
                              monthQty,
                              _chartType,
                              stepSize,
                              roundedMaxY,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return SizedBox.shrink();
                }
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChartTypeButton({
    required IconData icon,
    required ChartType type,
    required bool isDark,
  }) {
    final bool selected = _chartType == type;
    return IconButton(
      icon: Icon(
        icon,
        color: selected
            ? Colors.blue
            : (isDark ? Colors.white70 : const Color(0xFFC03355)),
      ),
      onPressed: () => setState(() => _chartType = type),
    );
  }

  void computeMonthlyQty(List<dynamic> moItems, String field) {
    monthQty = {};
    for (var mo in moItems) {
      print("momo${mo}");
      if (mo['date_start'] != null) {
        final date = DateTime.tryParse(mo['date_start']);
        if (date != null) {
          final month = date.month;
          final qty = mo[field] ?? 0;
          print("qty$qty");
          monthQty[month] = (monthQty[month] ?? 0) + qty;
        }
      }
    }
    print("monthQtymonthQty$monthQty");
  }

  Widget _buildChart(
    Map<int, num> monthQty,
    ChartType chartType,
    int stepSize,
    int roundedMaxY,
  ) {
    final barGroups = monthQty.entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            fromY: 0,
            toY: e.value.toDouble(),
            color: Colors.blue,
            width: 30,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();

    final lineSpots = monthQty.entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.toDouble()))
        .toList();

    const monthNames = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    switch (chartType) {
      case ChartType.bar:
        return BarChart(
          BarChartData(
            maxY: roundedMaxY.toDouble(),
            barGroups: barGroups,
            gridData: FlGridData(show: false),
            borderData: FlBorderData(
              show: true,
              border: const Border(
                left: BorderSide(color: Colors.black, width: 1),
                bottom: BorderSide(color: Colors.black, width: 1),
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: stepSize.toDouble(),
                  reservedSize: 40,
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final monthIndex = value.toInt();
                    if (monthQty.containsKey(monthIndex)) {
                      return Text(
                        monthNames[monthIndex],
                        style: GoogleFonts.inter(fontWeight: FontWeight.normal),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
          ),
        );

      case ChartType.line:
        return LineChart(
          LineChartData(
            minY: 0,
            maxY: roundedMaxY.toDouble(),
            lineBarsData: [
              LineChartBarData(
                spots: lineSpots,
                isCurved: true,
                color: Colors.blue,
                barWidth: 3,
              ),
            ],
            gridData: FlGridData(show: false),
            borderData: FlBorderData(
              show: true,
              border: const Border(
                left: BorderSide(color: Colors.black, width: 1),
                bottom: BorderSide(color: Colors.black, width: 1),
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: stepSize.toDouble(),
                  reservedSize: 40,
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final monthIndex = value.toInt();
                    if (monthQty.containsKey(monthIndex)) {
                      return Text(
                        monthNames[monthIndex],
                        style: GoogleFonts.inter(fontWeight: FontWeight.normal),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
            ),
          ),
        );

      case ChartType.pie:
        return PieChart(
          PieChartData(
            sections: monthQty.entries.map((e) {
              return PieChartSectionData(
                value: e.value.toDouble(),
                color: Colors.primaries[(e.key - 1) % Colors.primaries.length],
                radius: 50,
                title: '',
              );
            }).toList(),
          ),
        );
    }
  }
}

class MODataSource extends CalendarDataSource {
  MODataSource(List<Appointment> source) {
    appointments = source;
  }
}
