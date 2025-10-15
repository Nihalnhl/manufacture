import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:odoo_manufacturing_app/service/background_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'Dashboard/services/settings_storage_service.dart';
import 'Dashboard/widgets/motion_provider.dart';
import 'Dashboard/widgets/theme_provider.dart';
import 'LoginPage/pages/login_page.dart';
import 'LoginPage/pages/splash_screen.dart';
import 'package:provider/provider.dart';

import 'MO/pages/MoForm/service/mo_form_service.dart';
import 'MO/pages/MoList/service/hive/models.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(HiveProductAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(HiveWorkCenterAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(HiveBomAdapter());
  if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(HiveUserModelAdapter());

  // Open boxes safely
  if (!Hive.isBoxOpen('products')) await Hive.openBox<HiveProduct>('products');
  if (!Hive.isBoxOpen('bom')) await Hive.openBox<HiveBom>('bom');
  if (!Hive.isBoxOpen('users')) await Hive.openBox<HiveUserModel>('users');
  if (!Hive.isBoxOpen('workCenters')) await Hive.openBox<HiveWorkCenter>('workCenters');

  // Initialize SettingsStorageService
  final settingsStorageService = SettingsStorageService();
  await settingsStorageService.initialize();
  final reduceMotion = await settingsStorageService.getBool('reduceMotion') ?? false;

  // Initialize background service
  // await BackgroundService.initializeService();

  // runApp(LoginApp());
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(isDarkMode: false)),
        ChangeNotifierProvider(create: (_) => MotionProvider()..setReduceMotion(reduceMotion)),
        Provider<SettingsStorageService>.value(value: settingsStorageService),
      ],
      child: LoginApp(),
    ),
  );
}


class LoginApp extends StatefulWidget {
  @override
  _LoginAppState createState() => _LoginAppState();
}

class _LoginAppState extends State<LoginApp> {
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void toggleTheme(bool value) {
    setState(() {
      isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return MultiProvider(
      providers: [
        Provider<MoFormService>(create: (_) => MoFormService()),
        Provider<SettingsStorageService>(
          create: (_) => SettingsStorageService(),
        ),
      ],
      child: MaterialApp(
        title: 'Login Page',
        theme: ThemeData.light(),  // Light Theme
        darkTheme: ThemeData.dark().copyWith(
          primaryColor: const Color(0xFFBB2649),
          scaffoldBackgroundColor: Colors.black,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
        ), // Dark Theme
        themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        initialRoute: '/',
        routes: {
          '/': (context) => SplashScreen(),
          '/login': (context) => LoginScreen(),
        },
        onGenerateRoute: (settings) {
          // Use MotionProvider for custom transitions
          final motionProvider =
          Provider.of<MotionProvider>(navigatorKey.currentContext!,
              listen: false);

          WidgetBuilder builder;
          switch (settings.name) {
            case '/login':
              builder = (_) => const LoginScreen();
              break;
            case '/':
            default:
              builder = (_) => const SplashScreen();
          }

          return PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                builder(context),
            transitionDuration: motionProvider.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 300),
            reverseTransitionDuration: motionProvider.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 300),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              if (motionProvider.reduceMotion) return child;
              return FadeTransition(opacity: animation, child: child);
            },
          );
        },
      ),
    );
  }
}
