import 'dart:convert';

import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/lost_wo_reason.dart';
import '../model/work_order.dart';

class WorkOrderService {
  OdooClient? _client;
  int? userId;
  int? companyId;
  String url = '';

  Future<void> initializeClient() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getInt('userId') ?? 0;
    url = prefs.getString('url') ?? '';
    final db = prefs.getString('selectedDatabase') ?? '';
    final sessionId = prefs.getString('sessionId') ?? '';
    final serverVersion = prefs.getString('serverVersion') ?? '';
    final userLang = prefs.getString('userLang') ?? '';
    companyId = prefs.getInt('companyId') ?? 1;
    final allowedCompaniesStringList =
        prefs.getStringList('allowedCompanies') ?? [];

    if (url.isEmpty || db.isEmpty || sessionId.isEmpty) {
      throw Exception('URL, database, or session details not set');
    }

    final allowedCompanies = allowedCompaniesStringList
        .map((jsonString) => Company.fromJson(jsonDecode(jsonString)))
        .toList();

    final session = OdooSession(
      id: sessionId,
      userId: userId ?? 0,
      partnerId: prefs.getInt('partnerId') ?? 0,
      userLogin: prefs.getString('userLogin') ?? '',
      userName: prefs.getString('userName') ?? '',
      userLang: userLang,
      userTz: prefs.getString('userTimezone') ?? '',
      isSystem: prefs.getBool('isSystem') ?? false,
      dbName: db,
      serverVersion: serverVersion,
      companyId: companyId ?? 1,
      allowedCompanies: allowedCompanies,
    );

    _client = OdooClient(url, sessionId: session);
    print("_clientasdfghjk${session.userTz}");
  }

  Future<List<WorkOrder>> fetchWorkOrders() async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.workorder',
        'method': 'search_read',
        'args': [],
        'kwargs': {
          'fields': [
            'id',
            'name',
            'state',
            'workcenter_id',
            'product_id',
            'qty_remaining',
            'duration_expected',
            'duration',
          ],
        },
      });

      return (response ?? [])
          .map<WorkOrder>((json) => WorkOrder.fromJson(json))
          .toList();
    } catch (e) {
      print("Error fetching work orders: $e");
      return [];
    }
  }

  Future<List<LostWoReason>> loadLostReason() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;
      final lostReasonItems =
          await _client?.callKw({
                'model': 'mrp.workcenter.productivity.loss',
                'method': 'search_read',
                'args': [[]],
                'kwargs': {},
              })
              as List<dynamic>?;

      print("lostReasonItems: $lostReasonItems");
      if (lostReasonItems != null) {
        return lostReasonItems
            .map((item) => LostWoReason.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      print("Error in loadProducts: $e");
      return [];
    }
  }

  Future<dynamic> startWorkOrder(int workOrderId) async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.workorder',
        'method': 'button_start',
        'args': [
          [workOrderId],
        ],
        'kwargs': {},
      });
      print("response result: $response");

      return response != null;
    } catch (e) {
      print("Validation error: $e");
      return false;
    }
  }

  Future<dynamic> stopWorkOrder(int workOrderId) async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.workorder',
        'method': 'button_finish',
        'args': [
          [workOrderId],
        ],
        'kwargs': {},
      });
      print("response result: $response");

      return response != null;
    } catch (e) {
      print("Validation error: $e");
      return false;
    }
  }

  Future<dynamic> pauseWorkOrder(int workOrderId) async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.workorder',
        'method': 'button_pending',
        'args': [
          [workOrderId],
        ],
        'kwargs': {},
      });
      print("response result: $response");

      return response != null;
    } catch (e) {
      print("Validation error: $e");
      return false;
    }
  }

  Future<bool> blockWorkOrder(
    int workOrderId,
    int workCenterId,
    selectedReason,
    String description,
  ) async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.workcenter.productivity',
        'method': 'create',
        'args': [
          {
            'loss_id': selectedReason,
            'description': description,
            'workorder_id': workOrderId,
            'workcenter_id': workCenterId,
          },
        ],
        'kwargs': {},
      });

      print("Created productivity record ID: $response");

      await _client?.callKw({
        'model': 'mrp.workcenter.productivity',
        'method': 'button_block',
        'args': [
          [response],
        ],
        'kwargs': {},
      });

      print("Work Order blocked successfully.");
      return true;
    } catch (e) {
      print("Validation error in blockWorkOrder: $e");
      return false;
    }
  }

  Future<dynamic> unblockWorkOrder(int workOrderId, int workCenterId) async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.workorder',
        'method': 'button_unblock',
        'args': [
          [workOrderId],
        ],
        'kwargs': {},
      });
      print("response result: $response");

      return response != null;
    } catch (e) {
      print("Validation error: $e");
      return false;
    }
  }
}
