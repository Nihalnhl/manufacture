import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:odoo_manufacturing_app/LoginPage/pages/reset_password.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Dashboard/pages/dashboard_mo.dart';
import '../../Dashboard/widgets/motion_provider.dart';
import '../../service/background_service.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/login/login_event.dart';
import '../bloc/login/login_state.dart';
import '../services/auth_service.dart';
import '../services/network_service.dart';
import '../services/storage_service.dart';

class CredentialsPage extends StatefulWidget {
  final String protocol;
  final String url;
  final String database;

  const CredentialsPage({
    Key? key,
    required this.protocol,
    required this.url,
    required this.database,
  }) : super(key: key);

  @override
  State<CredentialsPage> createState() => _CredentialsPageState();
}

class _CredentialsPageState extends State<CredentialsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordVisible = false;

  Future<void> _saveUrlHistoryWithProtocol(String protocol, String url) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> urlHistory = prefs.getStringList('urlHistory') ?? [];

    final Map<String, String> entry = {'protocol': protocol, 'url': url};
    final String entryString = jsonEncode(entry);

    // Avoid duplicates
    if (!urlHistory.contains(entryString)) {
      urlHistory.add(entryString);
      await prefs.setStringList('urlHistory', urlHistory);
    }

    print('Saved URL with protocol: $entryString');
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    return BlocProvider(
      create: (_) =>
          LoginBloc(NetworkService(), AuthService(), StorageService()),
      child: Scaffold(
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
            Positioned(
              top: 0,
              left: 0,
              child: SafeArea(
                bottom: false,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap:
                    _isLoading ? null : () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(32),
                    child: Container(
                      height: 64,
                      width: 64,
                      alignment: Alignment.center,
                      child: Icon(
                        HugeIcons.strokeRoundedArrowLeft01,
                        color: _isLoading ? Colors.white54 : Colors.white,
                        size: 24,
                      ),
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
                                .cover, // ensures it fills the circle
                            // width: 40,
                            // height: 40,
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
                        child: BlocConsumer<LoginBloc, LoginState>(
                          listener: (context, state) async {
                            if (state is LoginSuccess) {
                              // Navigator.pushReplacement(
                              //   context,
                              //   MaterialPageRoute(builder: (_) => const DashboardMoPage()),
                              // );
                              Navigator.of(context).pushReplacement(
                                PageRouteBuilder(
                                  pageBuilder: (context, animation, secondaryAnimation) =>
                                  const DashboardMoPage(),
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
                          },
                          builder: (context, state) {
                            return Form(
                              key: _formKey,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Sign In',
                                    style: GoogleFonts.montserrat(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      fontSize: 32,
                                    ),
                                    // style: TextStyle(
                                    //   fontFamily: 'Roboto',
                                    //   fontWeight: FontWeight.w600,
                                    //   fontSize: 28,
                                    //   color: Colors.white,
                                    // ),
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
                                    style: GoogleFonts.manrope(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 30),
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
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {
                                        // Navigator.push(
                                        //   context,
                                        //   MaterialPageRoute(
                                        //     builder: (context) => ResetPasswordScreen(
                                        //       url: widget.protocol+widget.url,
                                        //       database: widget.database,
                                        //     ),
                                        //   ),
                                        // );
                                        Navigator.of(context).push(
                                          PageRouteBuilder(
                                            pageBuilder: (context, animation, secondaryAnimation) =>
                                                ResetPasswordScreen(
                                                  url: widget.protocol + widget.url,
                                                  database: widget.database,
                                                ),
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
                                        debugPrint('[LoginScreen] Navigation call completed');
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Forgot Password?',
                                        style: GoogleFonts.manrope(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white70,
                                        ),
                                        // style: TextStyle(
                                        //   fontSize: 15,
                                        //   fontWeight: FontWeight.bold,
                                        //   color: Colors.white70,
                                        // ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  if (state.error != null) ...[
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        state.error!,
                                        style: GoogleFonts.manrope(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        // Show loading immediately
                                        setState(() {
                                          _isLoading = true;
                                        });

                                        // Delay Bloc call slightly to allow UI to rebuild
                                        // Future.delayed(const Duration(milliseconds: 50), () {
                                          if (_formKey.currentState!.validate()) {
                                            final fullUrl = widget.protocol + widget.url;
                                            await _saveUrlHistoryWithProtocol(widget.protocol, widget.url);
                                            context.read<LoginBloc>().add(
                                              LoginSubmitted(
                                                url: fullUrl,
                                                database: widget.database,
                                                username: _usernameController.text.trim(),
                                                password: _passwordController.text.trim(),
                                              ),
                                            );
                                          } else {
                                            // Validation failed, stop loading
                                            setState(() {
                                              _isLoading = false;
                                            });
                                          }
                                        // });
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: _isLoading
                                          ? Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Signing',
                                            style: GoogleFonts.manrope(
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
                                        "Sign In",
                                        style: GoogleFonts.manrope(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        // style: TextStyle(
                                        //   fontSize: 18,
                                        //   fontWeight: FontWeight.bold,
                                        //   color: Colors.white,
                                        // ),
                                      ),
                                    ),

                                    // child: ElevatedButton(
                                    //   onPressed: () {
                                    //     setState(() {
                                    //       _isLoading = true;
                                    //     });
                                    //     print("_isLoading_isLoading$_isLoading");
                                    //     if (_formKey.currentState!.validate()) {
                                    //
                                    //       final fullUrl = widget.protocol + widget.url;
                                    //
                                    //       context.read<LoginBloc>().add(
                                    //         LoginSubmitted(
                                    //           url: fullUrl,
                                    //           database: widget.database,
                                    //           username: _usernameController.text.trim(),
                                    //           password: _passwordController.text.trim(),
                                    //         ),
                                    //       );
                                    //     }
                                    //   },
                                    //   style: ElevatedButton.styleFrom(
                                    //     backgroundColor: Colors.black,
                                    //     shape: RoundedRectangleBorder(
                                    //       borderRadius: BorderRadius.circular(12),
                                    //     ),
                                    //   ),
                                    //   child: _isLoading
                                    //       ? Row(
                                    //     mainAxisAlignment: MainAxisAlignment.center,
                                    //     children: [
                                    //       Text(
                                    //         'Logging',
                                    //         style: TextStyle(
                                    //           fontSize: 14,
                                    //           fontWeight: FontWeight.w600,
                                    //           color: Colors.white,
                                    //         ),
                                    //       ),
                                    //       const SizedBox(width: 12),
                                    //       LoadingAnimationWidget.staggeredDotsWave(
                                    //         color: Colors.white,
                                    //         size: 28,
                                    //       ),
                                    //     ],
                                    //   )
                                    //       : const Text(
                                    //     "Login",
                                    //     style: TextStyle(
                                    //       fontSize: 18,
                                    //       fontWeight: FontWeight.bold,
                                    //       color: Colors.white,
                                    //     ),
                                    //   ),
                                    // ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      style: GoogleFonts.manrope(color: Colors.black),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: GoogleFonts.manrope(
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
        errorStyle: GoogleFonts.manrope(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
