import 'dart:convert';
import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ManufacturingOrderService {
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

  Future<List<Map<String, dynamic>>> fetchManufacturingOrders(
    int page,
    int itemsPerPage, {
    String searchTerm = '',
    DateTime? scheduledDate,
    DateTime? endDate,
    String? status,
    String selectedView = "list",
  }) async {
    print("itemsPerPageitemsPerPage$itemsPerPage");
    try {
      final offset = page * itemsPerPage;
      List<dynamic> domain = [
        ['company_id', '=', companyId],
      ];

      if (searchTerm.isNotEmpty) {
        domain = [
          '|',
          '|',
          '|',
          ['name', 'ilike', searchTerm],
          ['state', 'ilike', searchTerm],
          ['product_id', 'ilike', searchTerm],
          ['bom_id', 'ilike', searchTerm],
          ['company_id', '=', companyId],
        ];
      }

      if (status != null && status.isNotEmpty) {
        switch (status) {
          case "Raw Materials":
            domain.add(['state', '=', 'draft']);
            break;

          case "Work in Progress":
            domain.add([
              'state',
              'in',
              ['progress', 'confirmed'],
            ]);
            break;

          case "Finished Goods":
            domain.add(['state', '=', 'done']);
            break;
        }
      }

      if (scheduledDate != null) {
        final dateStrStart =
            "${scheduledDate.year}-${scheduledDate.month.toString().padLeft(2, '0')}-${scheduledDate.day.toString().padLeft(2, '0')} 00:00:00";
        final dateStrEnd =
            "${scheduledDate.year}-${scheduledDate.month.toString().padLeft(2, '0')}-${scheduledDate.day.toString().padLeft(2, '0')} 23:59:59";
        domain.add(['date_start', '>=', dateStrStart]);
        domain.add(['date_start', '<=', dateStrEnd]);
      }

      if (endDate != null) {
        final dateStrStart =
            "${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')} 00:00:00";
        final dateStrEnd =
            "${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')} 23:59:59";
        domain.add(['date_finished', '>=', dateStrStart]);
        domain.add(['date_finished', '<=', dateStrEnd]);
      }
      print("selectedVdddiew$selectedView");
      final kwargs = <String, dynamic>{};

      if (selectedView != "calendar") {
        print("ppppppppppppppppppp");
        kwargs['limit'] = itemsPerPage;
        kwargs['offset'] = offset;
      } else{
        print("kwargskwargskwargs");
      }
      print("kwargs$kwargs");

      final MOItems = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'search_read',
        'args': [domain],
        'kwargs': kwargs,

        // 'kwargs': {'limit': itemsPerPage, 'offset': offset},
      });
      final states = (MOItems as List<dynamic>?)
          ?.map((item) => item['state'] as String? ?? 'Unknown')
          .toList() ??
          [];
      print("statesststatesatesstates$states");

      return List<Map<String, dynamic>>.from(MOItems ?? []);
    } catch (e) {
      print('Error fetching MO: $e');
      return [];
    }
  }

  Future<List<dynamic>> loadMo(int moId) async {
    try {
      final moItems =
          await _client?.callKw({
                'model': 'mrp.production',
                'method': 'search_read',
                'args': [
                  [
                    ['id', '=', moId],
                  ],
                ],
                'kwargs': {'fields': []},
              })
              as List<dynamic>?;

      print("moItems: ${jsonEncode(moItems)}");

      return moItems ?? [];
    } catch (e) {
      print("Error in loadMo: $e");
      return [];
    }
  }

  Future<List<dynamic>> loadProductDetails(int id) async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getInt('userId') ?? 0;

    final productItems = await _client?.callKw({
      'model': 'product.product',
      'method': 'search_read',
      'args': [
        [
          ['id', '=', id],
        ],
      ],
      'kwargs': {},
    });
    print("productItemssssssssssssssssssss$productItems");

    return productItems ?? [];
  }

  Future<List<dynamic>> loadProductsMoveLine(int id) async {
    print("2222222222222222222inttt$id");
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;

      final productItems =
          await _client?.callKw({
                'model': 'stock.move.line',
                'method': 'search_read',
                'args': [
                  [
                    ['move_id', '=', id],
                  ],
                ],
                'kwargs': {},
              })
              as List<dynamic>?;

      print("Products move lines: $productItems");

      if (productItems != null) {
        return productItems;
      }

      return [];
    } catch (e) {
      print("Error in loadProductsMoveLine: $e");
      return [];
    }
  }

  Future<List<dynamic>> loadStockScrap(int id) async {
    print("2222222222222222222inttt$id");
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;

      final scrapItems =
          await _client?.callKw({
                'model': 'stock.scrap',
                'method': 'search_read',
                'args': [
                  [
                    ['production_id', '=', id],
                  ],
                ],
                'kwargs': {},
              })
              as List<dynamic>?;

      print("Scrapsssssssssss: $scrapItems");

      if (scrapItems != null) {
        return scrapItems;
      }

      return [];
    } catch (e) {
      print("Error in loadStockScrap: $e");
      return [];
    }
  }

  Future<List<dynamic>> loadUnbuildOrders(int id) async {
    print("2222222222222222222inttt$id");
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;

      final unbuildItems =
          await _client?.callKw({
                'model': 'mrp.unbuild',
                'method': 'search_read',
                'args': [
                  [
                    ['mo_id', '=', id],
                  ],
                ],
                'kwargs': {},
              })
              as List<dynamic>?;

      print("Scrapsssssssssss: $unbuildItems");

      if (unbuildItems != null) {
        return unbuildItems;
      }

      return [];
    } catch (e) {
      print("Error in loadUnbuildOrders: $e");
      return [];
    }
  }

  Future<int?> addProductToLine(
    int moId,
    int productId,
    String productName,
    double toConsume,
    double quantity,
    int product_id,
  ) async {
    try {
      final result = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'write',
        'args': [
          moId,
          {
            'product_id': product_id,
            'move_raw_ids': [
              [
                0,
                0,
                {
                  'name': productName,
                  'product_id': productId,
                  'product_uom_qty': toConsume,
                  'quantity': quantity,
                },
              ],
            ],
          },
        ],
        'kwargs': {},
      });

      return result;
    } catch (e) {
      print('Error adding product to line: $e');
      return null;
    }
  }

  Future<bool> updateProductMove(
    int moveId,
    int productId,
    String productName,
    double quantity,
    double toConsume,
  ) async {
    try {
      final response = await _client?.callKw({
        'model': 'stock.move',
        'method': 'write',
        'args': [
          [moveId],
          {
            'product_id': productId,
            'name': productName,
            'quantity': quantity,
            'product_uom_qty': toConsume,
          },
        ],
        'kwargs': {},
      });
      return response != null;
    } catch (e) {
      print("Error updating product move: $e");
      return false;
    }
  }

  Future<bool> updateConsume(int moveId, bool consume) async {
    try {
      final response = await _client?.callKw({
        'model': 'stock.move',
        'method': 'write',
        'args': [
          [moveId],
          {'picked': consume},
        ],
        'kwargs': {},
      });
      return response != null;
    } catch (e) {
      print("Error updating product move: $e");
      return false;
    }
  }

  Future<bool> deleteProductMove(int moveId) async {
    try {
      final response = await _client?.callKw({
        'model': 'stock.move',
        'method': 'unlink',
        'args': [
          [moveId],
        ],
        'kwargs': {},
      });
      return response != null;
    } catch (e) {
      print("Error deleting product move: $e");
      return false;
    }
  }

  Future<dynamic> startWorkOrder(int moId, int workOrderId) async {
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

  Future<dynamic> stopWorkOrder(int moId, int workOrderId) async {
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

  Future<dynamic> pauseWorkOrder(int moId, int workOrderId) async {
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
    int moId,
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
            'production_id': moId,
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

  Future<dynamic> unblockWorkOrder(
    int moId,
    int workOrderId,
    int workCenterId,
  ) async {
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

  Future<dynamic> updateManufacturingDetails(
    Map<String, dynamic> updatedDetails,
    int id,
  ) async {
    print("updatedDetails$updatedDetails");
    try {
      final response = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'write',
        'args': [
          [id],
          updatedDetails,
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

  Future<dynamic> unbuildMo(dynamic moId) async {
    try {
      final create = await _client?.callKw({
        'model': 'mrp.unbuild',
        'method': 'create',
        'args': [
          {
            'mo_id': moId['id'],
            'product_id': (moId['product_id'] is List)
                ? moId['product_id'][0]
                : null,
            'product_qty': moId['product_qty'],
            'lot_id': (moId['lot_producing_id'] is List)
                ? moId['lot_producing_id'][0]
                : null,
          },
        ],
        'kwargs': {},
      });

      print("Create response: $create");

      if (create != null) {
        final response = await _client?.callKw({
          'model': 'mrp.unbuild',
          'method': 'action_validate',
          'args': [
            [create],
          ],
          'kwargs': {},
        });

        print("Validation response: $response");

        return response != null;
      }

      return false;
    } catch (e) {
      print("Validation error: $e");
      return false;
    }
  }

  Future<dynamic> scrapMo(moDetails) async {
    try {
      print("moDetailsmoDetails$moDetails");
      final create = await _client?.callKw({
        'model': 'stock.scrap',
        'method': 'create',
        'args': [moDetails],
        'kwargs': {},
      });

      print("Create response: $create");

      if (create != null) {
        final response = await _client?.callKw({
          'model': 'stock.scrap',
          'method': 'action_validate',
          'args': [
            [create],
          ],
          'kwargs': {},
        });

        print("Validation response: $response");

        return response != null;
      }

      return false;
    } catch (e) {
      print("Validation error: $e");
      return false;
    }
  }
}
