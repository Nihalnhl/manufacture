import 'dart:async';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../../MO/pages/MoForm/service/mo_form_service.dart';
import '../../MO/pages/MoList/service/hive/models.dart';

@pragma('vm:entry-point')
class BackgroundService {
  static final service = FlutterBackgroundService();

  /// Initialize Hive inside the background isolate
  static Future<void> initializeHive() async {
    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);

    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(HiveProductAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(HiveWorkCenterAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(HiveBomAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(HiveUserModelAdapter());

    if (!Hive.isBoxOpen('products')) await Hive.openBox<HiveProduct>('products');
    if (!Hive.isBoxOpen('bom')) await Hive.openBox<HiveBom>('bom');
    if (!Hive.isBoxOpen('users')) await Hive.openBox<HiveUserModel>('users');
    if (!Hive.isBoxOpen('workCenters')) await Hive.openBox<HiveWorkCenter>('workCenters');
  }

  /// Configure the background service
  static Future<void> initializeService() async {
    tz.initializeTimeZones();
    await initializeHive();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: false,
      ),
      iosConfiguration: IosConfiguration(
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }
  static Future<void> loadDataInBackground() async {
    print("🔥 Background: Loading data from Odoo");

    try {
      final odooService = MoFormService();
      await odooService.initializeClient();

      final products = await odooService.loadProducts();
      final hiveProducts =
      products.map((p) => HiveProduct(id: p.id, name: p.name)).toList();

      final boms = await odooService.loadBom();
      final hiveBoms = boms.map((b) => HiveBom(id: b.id, name: b.name)).toList();

      final users = await odooService.loadUsers();
      final hiveUsers =
      users.map((u) => HiveUserModel(id: u.id, name: u.name)).toList();

      final workCenters = await odooService.loadWorkCenters();
      final hiveWorkCenters =
      workCenters.map((w) => HiveWorkCenter(id: w.id, name: w.name)).toList();

      final productBox = Hive.box<HiveProduct>('products');
      final bomBox = Hive.box<HiveBom>('bom');
      final userBox = Hive.box<HiveUserModel>('users');
      final workCenterBox = Hive.box<HiveWorkCenter>('workCenters');

      await productBox.clear();
      await productBox.addAll(hiveProducts);

      await bomBox.clear();
      await bomBox.addAll(hiveBoms);

      await userBox.clear();
      await userBox.addAll(hiveUsers);

      await workCenterBox.clear();
      await workCenterBox.addAll(hiveWorkCenters);

      print("✅ Background data loaded and cached in Hive");
      print("🟢 Hive boxes closed successfully after saving data");
    } catch (e, stack) {
      print("❌ Error loading data in background: $e");
      print(stack);
    } finally{
      await Hive.box<HiveProduct>('products').close();
      await Hive.box<HiveBom>('bom').close();
      await Hive.box<HiveUserModel>('users').close();
      await Hive.box<HiveWorkCenter>('workCenters').close();
      print(Hive.isBoxOpen('products'));
    }
  }

}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  print("🔥 Background service started");

  await BackgroundService.initializeHive();
  await BackgroundService.loadDataInBackground();

  service.on('stopService').listen((event) {
    service.stopSelf();
  });
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}
