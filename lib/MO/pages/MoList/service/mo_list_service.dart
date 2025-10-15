import 'dart:convert';
import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../WorkOrders/model/work_order.dart';
import '../../MoForm/models/bom.dart';
import '../../MoForm/models/product.dart';
import '../../MoForm/models/stock_move.dart';
import '../../MoForm/models/user_model.dart';
import '../model/bom_model.dart';


class MoListService {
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

  Future<Map<String, dynamic>?> loadBomHeader(int bomId) async {
    try {
      // Step 1: get BOM -> product_tmpl_id
      final result = await _client?.callKw({
        'model': 'mrp.bom',
        'method': 'search_read',
        'args': [
          [
            ['id', '=', bomId],
          ],
        ],
        'kwargs': {
          'fields': ['product_tmpl_id'],
        },
      });

      if (result != null && result is List && result.isNotEmpty) {
        final productTmpl = result[0]['product_tmpl_id'] as List?;
        if (productTmpl == null || productTmpl.isEmpty) return null;

        final tmplId = productTmpl[0];

        // Step 2: get product_variant_id from product.template
        final product = await _client?.callKw({
          'model': 'product.template',
          'method': 'search_read',
          'args': [
            [
              ['id', '=', tmplId],
            ],
          ],
          'kwargs': {
            'fields': ['product_variant_id'],
          },
        });

        if (product != null && product is List && product.isNotEmpty) {
          final variant = product[0]['product_variant_id'] as List?;
          return {
            'variant_id': variant != null ? variant[0] : 0,
            'variant_name': variant != null ? variant[1] : '',
          };
        }
      }
      return null;
    } catch (e) {
      print("Error in loadBomHeader: $e");
      return null;
    }
  }


  Future<List<BomLineModel>> loadBomComponents(int bomId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;

      final result = await _client?.callKw({
        'model': 'mrp.bom.line',
        'method': 'search_read',
        'args': [
          [
            ['bom_id', '=', bomId],
          ],
        ],
        'kwargs': {
          'fields': ['product_id', 'product_qty'],
        },
      });

      if (result == null) return [];

      return (result as List)
          .map((line) => BomLineModel.fromJson(line))
          .toList();
    } catch (e) {
      print("Error in loadBomComponents: $e");
      return [];
    }
  }


  Future<List<Product>> loadProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;
      final productItems =
      await _client?.callKw({
        'model': 'product.product',
        'method': 'search_read',
        'args': [[]],
        'kwargs': {},
      })
      as List<dynamic>?;

      print("Products: $productItems");
      if (productItems != null) {
        return productItems.map((item) => Product.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Error in loadProducts: $e");
      return [];
    }
  }

  Future<List<Bom>> loadBom() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;
      final bomDetails =
      await _client?.callKw({
        'model': 'mrp.bom',
        'method': 'search_read',
        'args': [[]],
        'kwargs': {},
      })
      as List<dynamic>?;

      print("bomDetails: $bomDetails");
      if (bomDetails != null) {
        return bomDetails.map((item) => Bom.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Error in loadProducts: $e");
      return [];
    }
  }

  Future<List<UserModel>> loadUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;
      final userDetails =
      await _client?.callKw({
        'model': 'res.users',
        'method': 'search_read',
        'args': [[]],
        'kwargs': {},
      })
      as List<dynamic>?;

      print("userDetails: $userDetails");
      if (userDetails != null) {
        return userDetails.map((item) => UserModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Error in loadProducts: $e");
      return [];
    }
  }


  Future<bool> createNewManufacturingOrder(moData) async{
    print("moDatamoDatamoData$moData");
    print("moData['moCreate']${moData['workOrderData']}");
    try {
      final moveRawIds = (moData['productData'] as List).map((prod) {
        return [
          0, // command: create
          0,
          {
            'product_id': prod['product_id'],
            'product_uom_qty': prod['product_uom_qty'],
          }
        ];
      }).toList();
      final workOrderIds = (moData['workOrderData'] as List).map((mo) {
        print("momomomomo$mo");
        return [
          0, // command: create
          0,
          {
            'name': mo['name'],
            'workcenter_id': mo['workcenter_id'],
            'duration_expected': mo['duration_expected'],
            'product_uom_id': mo['product_uom_id']
          }
        ];
      }).toList();
      final moCreateData = {
        ...moData['moCreate'],
        'move_raw_ids': moveRawIds,
        'workorder_ids' :workOrderIds
      };

      final moResponse = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'create',
        'args': [
          moCreateData
        ],
        'kwargs': {},
      });

      print("Created moResponse record ID: $moResponse");

      return true;
    } catch (e) {
      print("Validation error in blockWorkOrder: $e");
      return false;
    }
  }

  Future<List<dynamic>> loadActivityType() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;

      final activityType =
      await _client?.callKw({
        'model': 'mail.activity.type',
        'method': 'search_read',
        'args': [[]],
        'kwargs': {},
      });

      if (activityType != null && activityType is List) {
        return activityType;
      }
      return [];
    } catch (e) {
      print("Error loading activity type: $e");
      return [];
    }
  }


  Future<bool> schedule(details) async {
    try {
      print("detailsdetailsdetailssdfghj$details");
      final createResponse = await _client?.callKw({
        'model': 'mail.activity.schedule',
        'method': 'create',
        'args': [
          details
        ],
        'kwargs': {},
      });

      print("Action Done response: $createResponse");

      if (createResponse != null) {
        final scheduleResponse = await _client?.callKw({
          'model': 'mail.activity.schedule',
          'method': 'action_schedule_activities',
          'args': [
            [createResponse]
          ],
          'kwargs': {},
        });

        print("Action Validate response: $scheduleResponse");

        return scheduleResponse != null;
      }

      return false;
    } catch (e) {
      print("Confirm Scrap error: $e");
      return false;
    }
  }

}
