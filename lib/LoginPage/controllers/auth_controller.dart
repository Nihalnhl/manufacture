import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Dashboard/pages/dashboard_mo.dart';
import '../../Dashboard/widgets/motion_provider.dart';
import '../models/auth_model.dart';
import '../pages/get_started_screen.dart';
import '../pages/login_page.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthController {
  final AuthService _authService;
  final StorageService _storageService;

  AuthController({
    required AuthService authService,
    required StorageService storageService,
  }) : _authService = authService,
       _storageService = storageService;

  Future<AuthModel> checkLoginStatus() async {
    final status = await _storageService.getLoginStatus();
    return AuthModel(
      isLoggedIn: status['isLoggedIn'],
      useLocalAuth: status['useLocalAuth'],
    );
  }

  Future<void> handleAuthentication(
    BuildContext context,
    AuthModel authModel,
  ) async {
    if (authModel.isLoggedIn) {
      if (authModel.useLocalAuth) {
        final authResult = await _authService.authenticateWithBiometrics();
        if (authResult == AuthenticationResult.success ||
            authResult == AuthenticationResult.unavailable) {
          await _navigateToDashboard(context);
        } else {
          await _navigateToLogin(context);
        }
      } else {
        await _navigateToDashboard(context);
      }
    } else {
      await _navigateToLogin(context);
    }
  }

  Future<void> _navigateToDashboard(BuildContext context) async {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardMoPage()),
    );
  }

  Future<void> _navigateToLogin(BuildContext context) async {

    final motionProvider = Provider.of<MotionProvider>(context, listen: false);
    final prefs = await SharedPreferences.getInstance();
    bool isGetStarted = prefs.getBool('hasSeenGetStarted')?? false;
    if(isGetStarted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          // pageBuilder: (context, animation,
          //     secondaryAnimation) => const GetStartedScreen(),
          pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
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
        ),
      );
    }else{
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation,
              secondaryAnimation) => const GetStartedScreen(),
          // pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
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
        ),
      );
    }
  }
  //   Navigator.pushReplacement(
  //     context,
  //     MaterialPageRoute(builder: (context) => LoginScreen()),
  //   );
  // }
}
