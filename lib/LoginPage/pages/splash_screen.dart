import 'dart:async';
import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late AuthController _authController;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(
      authService: AuthService(),
      storageService: StorageService(),
    );
    _startAuthCheck();
  }

  Future<void> _startAuthCheck() async {
    await Future.delayed(const Duration(seconds: 3));
    final authModel = await _authController.checkLoginStatus();
    await _authController.handleAuthentication(context, authModel);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          'assets/splash.jpeg',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.local_shipping,
            size: 60,
            color: Color(0xFF7D4CDB),
          ),
        ),
      ),
    );
  }
}
