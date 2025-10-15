import 'dart:convert';
import 'dart:ffi';

import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/scrap.dart';

class ScrapService {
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

  Future<List<Map<String, dynamic>>?> loadProduct() async{
    final response = await _client?.callKw({
      'model': 'product.product',
      'method': 'search_read',
      'args': [],
      'kwargs': {
        'fields': [
          'id', 'name'
        ]
      }
    });
    print("responseddddddd$response");
    if (response is List) {
      return List<Map<String, dynamic>>.from(response);
    } else {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> loadMo() async{
    final response = await _client?.callKw({
      'model': 'mrp.production',
      'method': 'search_read',
      'args': [],
      'kwargs': {
        'fields': [
          'id', 'name'
        ]
      }
    });
    print("responseddddddd$response");
    if (response is List) {
      return List<Map<String, dynamic>>.from(response);
    } else {
      return null;
    }
  }


  Future<List<Map<String, dynamic>>?> loadCompany() async{
    final response = await _client?.callKw({
      'model': 'res.company',
      'method': 'search_read',
      'args': [],
      'kwargs': {
        'fields': [
          'id', 'name'
        ]
      }
    });
    print("responseddddddd$response");
    if (response is List) {
      return List<Map<String, dynamic>>.from(response);
    } else {
      return null;
    }
  }

  Future<List<ScrapItem>> loadScrap() async {
    final response = await _client?.callKw({
      'model': 'stock.scrap',
      'method': 'search_read',
      'args': [],
      'kwargs': {
        'fields': [
          'id',
          'name',
          'scrap_qty',
          'state',
          'product_id',
          'date_done',
          'production_id',
          'origin',
          'company_id',
          'should_replenish',
        ],
      },
    });
    print("responseddddddd$response");
    return (response ?? [])
        .map<ScrapItem>((json) => ScrapItem.fromJson(json))
        .toList();
  }

  Future<List<Map<String, dynamic>>?> loadScrapForm(int scrapId) async {
    if (_client == null) return null;

    final response = await _client!.callKw({
      'model': 'stock.scrap',
      'method': 'search_read',
      'args': [
        [
          ['id', '=', scrapId]
        ]
      ],
      'kwargs': {
        'fields': [
          'id',
          'name',
          'scrap_qty',
          'state',
          'product_id',
          'date_done',
          'production_id',
          'origin',
          'company_id',
          'should_replenish',
        ],
      },
    });

    print("Scrap Form Response: $response");

    if (response is List) {
      return List<Map<String, dynamic>>.from(response);
    } else {
      return null;
    }
  }

  Future<dynamic> validateScrap(int scrapId) async {
    try {
      final response = await _client?.callKw({
        'model': 'stock.scrap',
        'method': 'action_validate',
        'args': [
          [scrapId]
        ],
        'kwargs': {},
      });

      print("Validate Response: $response");

      return response;
    } catch (e) {
      print("Validation error: $e");
      return null;
    }
  }


  Future<bool> confirmScrap({
    required int scrapId,
    required int productId,
    required int locationId,
    required String uom,
    required double qty,
  }) async {
    try {
      // Step 1: Trigger the "Done" action on the warning
      final createResponse = await _client?.callKw({
        'model': 'stock.warn.insufficient.qty.scrap',
        'method': 'create',
        'args': [
          {
            'scrap_id': scrapId,
            'product_id': productId,
            'location_id': locationId,
            'product_uom_name': uom,
            'quantity': qty,
          }
        ],
        'kwargs': {},
      });

      print("Action Done response: $createResponse");

      if (createResponse != null) {
        // Step 2: Validate the warning
        final doneResponse = await _client?.callKw({
          'model': 'stock.warn.insufficient.qty.scrap',
          'method': 'action_done',
          'args': [
            [createResponse]
          ],
          'kwargs': {},
        });

        print("Action Validate response: $doneResponse");

        return doneResponse != null; // success if Odoo returns something
      }

      return false; // doneResponse null → failed
    } catch (e) {
      print("Confirm Scrap error: $e");
      return false;
    }
  }


  Future<bool> updateScrap(int scrapId, details) async {
    try {
      final response = await _client?.callKw({
        'model': 'stock.scrap',
        'method': 'write',
        'args': [
          [scrapId],details
        ],
        'kwargs': {},
      });

      print("Validate Response: $response");
      return true;
    } catch (e) {
      print("Validation error: $e");
      return false;
    }
  }

}
