import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../LoginPage/services/auth_service.dart';
import '../../../LoginPage/services/storage_service.dart';
import '../../widgets/motion_provider.dart';
import '../dashboard_mo.dart';

class SwitchAccountScreen extends StatefulWidget {
  const SwitchAccountScreen({super.key});

  @override
  State<SwitchAccountScreen> createState() => _SwitchAccountScreenState();
}

class _SwitchAccountScreenState extends State<SwitchAccountScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _addAccount() async {
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    if (!_loginFormKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Replace these with your actual URL/database
      final prefs = await SharedPreferences.getInstance();
      final url = prefs.getString('url') ?? '';
      final dbName = prefs.getString('selectedDatabase') ?? '';

      if (url.isEmpty || dbName.isEmpty) {
        throw Exception("No active session found. Please log in again.");
      }

      // Authenticate using AuthService
      final authService = AuthService();
      final session = await authService.authenticateOdoo(
        url: url,
        database: dbName,
        username: _usernameController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (session == null) throw Exception("Authentication failed.");

      // Store session locally
      final storageService = StorageService();
      await storageService.saveSession(session);
      await storageService.saveLoginState(
        isLoggedIn: true,
        database: dbName,
        url: url,
        password: _passwordController.text.trim(),
      );
      await storageService.saveAccount({
        'userName': session.userName,
        'userLogin': session.userLogin,
        'userId': session.userId,
        'sessionId': session.sessionId,
        'serverVersion': session.serverVersion,
        'userLang': session.userLang,
        'partnerId': session.partnerId,
        'userTimezone': session.userTimezone,
        'companyId': session.companyId,
        'companyName': session.companyName,
        'isSystem': session.isSystem,
        'url': url,
        'database': dbName,
        'password': _passwordController.text.trim(),
        'image': '', // optional base64 profile image
      });

      await prefs.setString('lastUsername', _usernameController.text.trim());

      // if (context.mounted) {
      //   Navigator.pushAndRemoveUntil(
      //     context,
      //     MaterialPageRoute(builder: (_) => const DashboardMoPage()),
      //     (route) => false,
      //   );
      // }
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const DashboardMoPage(),
            transitionDuration: motionProvider.reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
            reverseTransitionDuration: motionProvider.reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              if (motionProvider.reduceMotion) return child;
              return FadeTransition(opacity: animation, child: child);
            },
          ),
              (route) => false,
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[950] : Colors.grey[50],
                image: DecorationImage(
                  image: AssetImage("assets/background.png"),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    isDark
                        ? Colors.black.withOpacity(1)
                        : Colors.white.withOpacity(1),
                    BlendMode.dstATop,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 80),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: ClipOval(
                        child: Image.asset(
                          'assets/moboo.jpg',
                          fit: BoxFit
                              .cover,
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Manufacturing App',
                      style: GoogleFonts.montserrat(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontSize: 24,
                      ),
                      // style: TextStyle(
                      //   fontFamily: 'Roboto',
                      //   fontWeight: FontWeight.w600,
                      //   fontSize: 28,
                      //   color: Colors.white,
                      // ),
                    ),
                  ],
                ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          const SizedBox(height: 45),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              "Add New Account",
                              style: GoogleFonts.montserrat(
                                fontSize: 32,
                                fontWeight: FontWeight.w600,
                                color: Colors.white
                              ),
                            ),
                          ),
                          // const SizedBox(height: 6),
                          // Row(
                          //   mainAxisAlignment: MainAxisAlignment.center,
                          //   children: [
                          //     CircleAvatar(
                          //       radius: 20,
                          //       backgroundColor: Colors.white,
                          //       child: ClipOval(
                          //         child: Image.asset(
                          //           'assets/moboo.jpg',
                          //           fit: BoxFit
                          //               .cover,
                          //         ),
                          //       ),
                          //     ),
                          //     SizedBox(width: 10),
                          //     Text(
                          //       'Manufacturing App',
                          //       style: GoogleFonts.montserrat(
                          //         fontWeight: FontWeight.w600,
                          //         color: Colors.white,
                          //         fontSize: 24,
                          //       ),
                          //       // style: TextStyle(
                          //       //   fontFamily: 'Roboto',
                          //       //   fontWeight: FontWeight.w600,
                          //       //   fontSize: 28,
                          //       //   color: Colors.white,
                          //       // ),
                          //     ),
                          //   ],
                          // ),
                          const SizedBox(height: 6),
                          Text(
                            'Enter your credentials to continue',
                            // style: TextStyle(
                            //   fontSize: 17,
                            //   color: Colors.white,
                            //   fontFamily: 'Roboto',
                            // ),
                            style: GoogleFonts.montserrat(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 30),
                          Form(
                            key: _loginFormKey,
                            child: AutofillGroup(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Text(
                                  //   "Email",
                                  //   style: GoogleFonts.manrope(
                                  //     fontSize: 14,
                                  //     fontWeight: FontWeight.w500,
                                  //     color: Colors.white,
                                  //   ),
                                  // ),
                                  // const SizedBox(height: 8),
                                  _buildInputField(
                                    controller: _usernameController,
                                    label: "Email",
                                    icon: Icons.mail,
                                  ),
                                  const SizedBox(height: 20),

                                  _buildInputField(
                                    controller: _passwordController,
                                    label: "Password",
                                    obscure: true,
                                    icon: Icons.lock,
                                    isPasswordField: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                _errorMessage!,
                                style: GoogleFonts.montserrat(color: Colors.red),
                              ),
                            ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _addAccount,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Adding',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        LoadingAnimationWidget.staggeredDotsWave(
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'Add Account',
                                      style: GoogleFonts.montserrat(
                                        color: Color(0xFFFFFFFF),
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    bool obscure = false,
    IconData? icon,
    Function(String)? onChanged,
    bool isPasswordField = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPasswordField ? !_isPasswordVisible : obscure,
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '$label is required';
        }
        return null;
      },
      style: GoogleFonts.montserrat(color: Colors.black),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Colors.black.withOpacity(.4)),
        // hintStyle: const TextStyle(
        //   color: Color(0xFF610B18),
        //   fontWeight: FontWeight.bold,
        //   fontFamily: 'Roboto',
        // ),
        prefixIcon: icon != null
            ? Icon(
            icon,
            color: Colors.black26
        ): null,
        suffixIcon: isPasswordField
            ? IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: _isPasswordVisible?Colors.black26:Colors.black54,
          ),
          onPressed: () {
            setState(() {
              _isPasswordVisible = !_isPasswordVisible;
            });
          },
        )
            : null,
        filled: true,
        fillColor: Colors.grey.shade100,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        errorStyle: GoogleFonts.montserrat(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
