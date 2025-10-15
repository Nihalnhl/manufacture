import 'dart:convert';
import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bom.dart';
import '../models/lost_reason.dart';
import '../models/mo_work_order.dart';
import '../models/product.dart';
import '../models/stock_move.dart';
import '../models/user_model.dart';
import '../models/work_center.dart';

class MoFormService {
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

  Future<List<StockMove>> loadProductMoves(int moId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;
      final mrp = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'search_read',
        'args': [
          [
            ['id', '=', moId],
          ],
        ],
        'kwargs': {},
      });

      if (mrp != null && mrp is List && mrp.isNotEmpty) {
        final mrpRecord = mrp.first as Map<String, dynamic>;
        print("mrp['move_id']: ${mrpRecord['move_raw_ids']}");

        final moveItems =
            await _client?.callKw({
                  'model': 'stock.move',
                  'method': 'search_read',
                  'args': [
                    [
                      ['id', 'in', mrpRecord['move_raw_ids']],
                    ],
                  ],
                  'kwargs': {},
                })
                as List<dynamic>?;

        print("movejjjjjjItems: $moveItems");
        if (moveItems != null) {
          return moveItems.map((item) => StockMove.fromJson(item)).toList();
        }
      }
      return [];
    } catch (e) {
      print("Error in loadProductMoves: $e");
      return [];
    }
  }

  Future<List<MoWorkOrder>> loadWorkOrders(int moId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;
      final mrp = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'search_read',
        'args': [
          [
            ['id', '=', moId],
          ],
        ],
        'kwargs': {},
      });

      if (mrp != null && mrp is List && mrp.isNotEmpty) {
        final mrpRecord = mrp.first as Map<String, dynamic>;
        print("mrp['move_id']: ${mrpRecord['workorder_ids']}");

        final moveItems =
            await _client?.callKw({
                  'model': 'mrp.workorder',
                  'method': 'search_read',
                  'args': [
                    [
                      ['id', 'in', mrpRecord['workorder_ids']],
                    ],
                  ],
                  'kwargs': {},
                })
                as List<dynamic>?;

        print("movejjjjjjItems: $moveItems");
        if (moveItems != null) {
          return moveItems.map((item) => MoWorkOrder.fromJson(item)).toList();
        }
      }
      return [];
    } catch (e) {
      print("Error in loadProductMoves: $e");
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

  Future<List<WorkCenter>> loadWorkCenters() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;
      final workCenterDetails =
          await _client?.callKw({
                'model': 'mrp.workcenter',
                'method': 'search_read',
                'args': [[]],
                'kwargs': {},
              })
              as List<dynamic>?;

      print("workCenterDetails: $workCenterDetails");
      if (workCenterDetails != null) {
        return workCenterDetails
            .map((item) => WorkCenter.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      print("Error in loadProducts: $e");
      return [];
    }
  }

  Future<List<Product>> loadProductScrap(
    moItem,
    List<StockMove> moveProducts,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;

      List<dynamic> productItems;
      List<dynamic> productIds = [];

      print(moItem[0]['state']);

      if (moItem[0]['state'] == 'done') {
        productItems =
            await _client?.callKw({
                  'model': 'product.product',
                  'method': 'search_read',
                  'args': [
                    [
                      ['id', '=', moItem[0]['product_id'][0]],
                    ],
                  ],
                  'kwargs': {},
                })
                as List<dynamic>? ??
            [];
      } else {
        print("hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh");
        for (var stockMove in moveProducts) {
          if (stockMove.productId != null && stockMove.productId!.isNotEmpty) {
            productIds.add(stockMove.productId![0]);
          }
        }

        print("productIdsproductIdsproductIds$productIds");

        productItems =
            await _client?.callKw({
                  'model': 'product.product',
                  'method': 'search_read',
                  'args': [
                    [
                      ['id', 'in', productIds],
                    ],
                  ],
                  'kwargs': {},
                })
                as List<dynamic>? ??
            [];
      }

      print("Products: $productItems");

      return productItems.map((item) => Product.fromJson(item)).toList();
    } catch (e) {
      print("Error in loadProducts: $e");
      return [];
    }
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

  Future<List<LostReason>> loadLostReason() async {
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
            .map((item) => LostReason.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      print("Error in loadProducts: $e");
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
      print("asdfghj$response");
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

  Future<dynamic> produceAll(int moId) async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'button_mark_done',
        'args': [
          [moId],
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

  Future<dynamic> cancelMo(int moId) async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'action_cancel',
        'args': [
          [moId],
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


  Future<dynamic> confirmMo(int moId) async {
    try {
      final response = await _client?.callKw({
        'model': 'mrp.production',
        'method': 'action_confirm',
        'args': [
          [moId],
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

  Future<dynamic> updateWorkOrderDetails(
    Map<String, dynamic> updatedDetails,
  ) async {
    print("updatedDetails$updatedDetails");
    try {
      final response = await _client?.callKw({
        'model': 'mrp.workorder',
        'method': 'create',
        'args': [updatedDetails],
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
      print("moIdmoIdmoId$moId");
      final create = await _client?.callKw({
        'model': 'mrp.unbuild',
        'method': 'create',
        'args': [
          {
            'mo_id': moId[0]['id'],
            'product_id': (moId[0]['product_id'] is List)
                ? moId[0]['product_id'][0]
                : null,
            'product_qty': moId[0]['product_qty'],
            'lot_id': (moId[0]['lot_producing_id'] is List)
                ? moId[0]['lot_producing_id'][0]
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
