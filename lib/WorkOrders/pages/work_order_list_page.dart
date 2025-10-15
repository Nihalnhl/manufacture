import 'dart:async';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../data/work_order_timer_manager.dart';
import '../model/lost_wo_reason.dart';
import '../model/work_order.dart';
import '../service/work_order_service.dart';
import '../widget/work_order_card.dart';

class WorkOrderListPage extends StatefulWidget {
  const WorkOrderListPage({super.key});

  @override
  State<WorkOrderListPage> createState() => _WorkOrderListPageState();
}

class _WorkOrderListPageState extends State<WorkOrderListPage> {
  List<WorkOrder> _workOrders = [];
  Set<int> _blockedIds = {};
  bool _isLoading = true;
  String? _errorMessage;
  List<LostWoReason> lostReason = [];
  int? selectedReason;
  String? selectedReasonName;
  Timer? _timer;
  final timerManager = WorkOrderTimerManager();
  Timer? _uiTimer;


  @override
  void initState() {
    super.initState();
    _loadWorkOrders();

    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadWorkOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final odooMoService = WorkOrderService();
      await odooMoService.initializeClient();
      final workOrders = await odooMoService.fetchWorkOrders();
      final _lostReason = await odooMoService.loadLostReason();

      setState(() {
        _workOrders = workOrders;
        lostReason = _lostReason;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Something went wrong please try again later';
        _isLoading = false;
      });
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

  void _startWorkOrder(int id, String formattedDuration) async {
    final odooMoService = WorkOrderService();
    await odooMoService.initializeClient();
    odooMoService.startWorkOrder(id);

    final alreadyElapsed = _parseFormattedDuration(formattedDuration);
    timerManager.start(id, alreadyElapsed);

    setState(() {});
  }

  void _pauseWorkOrder(int id) async {
    final odooMoService = WorkOrderService();
    await odooMoService.initializeClient();
    await odooMoService.pauseWorkOrder(id);

    timerManager.pause(id);

    final updatedWorkOrders = await odooMoService.fetchWorkOrders();

    setState(() {
      _workOrders = updatedWorkOrders;
    });
  }

  void _stopWorkOrder(int id) async {
    final odooMoService = WorkOrderService();
    await odooMoService.initializeClient();
    await odooMoService.stopWorkOrder(id);

    timerManager.stop(id);

    final updatedWorkOrders = await odooMoService.fetchWorkOrders();

    setState(() {
      _workOrders = updatedWorkOrders;
    });
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: _isLoading
          ? ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: 5,
              itemBuilder: (context, index) {
                return Shimmer.fromColors(
                  baseColor: isDark?Color(0xFF2A2A2A):Colors.grey[300]!,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(height: 16, width: 150, color: Colors.white),
                        const SizedBox(height: 10),
                        Container(
                          height: 14,
                          width: double.infinity,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 10),
                        Container(height: 14, width: 200, color: Colors.white),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Container(
                              height: 36,
                              width: 80,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 10),
                            Container(
                              height: 36,
                              width: 80,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          : _workOrders.isEmpty
          ? RefreshIndicator(
              onRefresh: _loadWorkOrders,
              child: ListView(
                children: [
                  const SizedBox(height: 200),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.work_off_outlined,
                          color: isDark ? Colors.white : Color(0xFFC03355),
                          size: 80,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "No work orders found",
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFFC03355),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadWorkOrders,
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _workOrders.length,
                itemBuilder: (context, index) {
                  final wo = _workOrders[index];
                  return WorkOrderCard(
                    workOrder: wo,
                    isBlocked: _blockedIds.contains(wo.id),
                    isStarted: timerManager.isRunning(wo.id),
                      realDuration: timerManager.isRunning(wo.id)
                          ? timerManager.getElapsed(wo.id)
                          : _parseFormattedDuration(wo.formattedDuration),
                    onStart: () => _startWorkOrder(wo.id, wo.formattedDuration),
                    onPause: () => _pauseWorkOrder(wo.id),
                    onDone: () => _stopWorkOrder(wo.id),
                  );
                },
              ),
            ),
    );
  }
}
