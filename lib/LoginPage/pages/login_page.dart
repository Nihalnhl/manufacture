import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

import '../../Dashboard/pages/dashboard_mo.dart';
import '../../Dashboard/widgets/motion_provider.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/login/login_event.dart';
import '../bloc/login/login_state.dart';
import '../services/auth_service.dart';
import '../services/network_service.dart';
import '../services/storage_service.dart';
import 'credential_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  String selectedProtocol = 'https://'; // 👈 now mutable

  final Color primaryColor = const Color(0xFFC03355);
  bool showError = false;
  List<String> _urlSuggestions = [];


  @override
  void initState() {
    super.initState();
    _loadUrlHistory();
  }

  Future<void> _loadUrlHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final urls = prefs.getStringList('urlHistory') ?? [];

    _urlSuggestions = urls
        .map((entry) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(entry);
        if (decoded['protocol'] == selectedProtocol) {
          return decoded['url'] as String;
        }
      } catch (_) {
        if (entry.startsWith(selectedProtocol)) {
          return entry.replaceFirst(selectedProtocol, '');
        }
      }
      return null;
    })
        .whereType<String>()
        .toList();

    setState(() {});
    print('_urlSuggestions: $_urlSuggestions');
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    return BlocProvider(
      create: (_) =>
          LoginBloc(NetworkService(), AuthService(), StorageService()),
      child: Scaffold(
        body: Container(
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
          child: Theme(
            data: Theme.of(context).copyWith(
              inputDecorationTheme: InputDecorationTheme(
                errorStyle: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            child: BlocConsumer<LoginBloc, LoginState>(
              listener: (context, state) {
                // if (state is LoginSuccess) {
                //   Navigator.pushReplacement(
                //     context,
                //     MaterialPageRoute(builder: (_) => const DashboardMoPage()),
                //   );
                // }
              },
              builder: (context, state) {
                return Padding(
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
                            child: Form(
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
                                  const SizedBox(height: 6),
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
                                  //               .cover, // ensures it fills the circle
                                  //           // width: 40,
                                  //           // height: 40,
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
                                  // const SizedBox(height: 6),
                                  Text(
                                    'Configure your server connection',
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

                                  // Server URL
                                  _buildInputField(
                                    controller: _urlController,
                                    label: "Enter Server Address",
                                      state: state, context: context,
                                    onChanged: (url) {
                                      setState(() {
                                        showError = false;
                                      });
                                      context.read<LoginBloc>().add(
                                        UrlChanged(selectedProtocol + url),
                                      );
                                    }
                                  ),
                                  const SizedBox(height: 20),
                                  if (state.databases.isNotEmpty)
                                    _buildDropdown(state: state, context: context),
                                  if(showError) ...[
                                  if (state.error != null) ...[
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        state.error!,
                                        style: GoogleFonts.manrope(color: Colors.white),
                                      ),
                                    ),
                                                ],
                                  ],
                                  const SizedBox(height: 30),

                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        elevation: 5,
                                      ),
                                      onPressed:  state.selectedDatabase == null ? null
                                          : () {
                                        setState(() {
                                          showError = true;
                                        });
                                        if (state.error == null){
                                              if (_formKey.currentState!.validate()) {
                                                // Navigator.push(
                                                //   context,
                                                //   MaterialPageRoute(
                                                //     builder: (_) => BlocProvider.value(
                                                //       value: context.read<LoginBloc>(),
                                                //       child: CredentialsPage(
                                                //         protocol: selectedProtocol,
                                                //         url: _urlController.text,
                                                //         database:
                                                //             state.selectedDatabase ??
                                                //             "",
                                                //       ),
                                                //     ),
                                                //   ),
                                                // );
                                                final loginBloc = context.read<LoginBloc>();
                                                Navigator.of(context).push(
                                                  PageRouteBuilder(
                                                    pageBuilder: (context, animation, secondaryAnimation) =>
                                                        BlocProvider.value(
                                                          value: loginBloc,
                                                          child: CredentialsPage(
                                                            protocol: selectedProtocol,
                                                            url: _urlController.text,
                                                            database: state.selectedDatabase ?? "",
                                                          ),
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
                                                // Navigator.of(context).push(
                                                //   PageRouteBuilder(
                                                //     pageBuilder: (context, animation, secondaryAnimation) => BlocProvider.value(
                                                //       value: context.read<LoginBloc>(),
                                                //       child: CredentialsPage(
                                                //         protocol: selectedProtocol,
                                                //         url: _urlController.text,
                                                //         database: state.selectedDatabase ?? "",
                                                //       ),
                                                //     ),
                                                //     transitionDuration: motionProvider.reduceMotion
                                                //         ? Duration.zero
                                                //         : const Duration(milliseconds: 300),
                                                //     reverseTransitionDuration: motionProvider.reduceMotion
                                                //         ? Duration.zero
                                                //         : const Duration(milliseconds: 300),
                                                //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                                //       if (motionProvider.reduceMotion) return child;
                                                //       return FadeTransition(opacity: animation, child: child);
                                                //     },
                                                //   ),
                                                // );
                                              }
                                              }
                                            },

                                      child: Text(
                                              "Next",
                                        style: GoogleFonts.manrope(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 50),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Widget _buildInputField({
  //   required TextEditingController controller,
  //   required String label,
  //   bool obscure = false,
  //   Function(String)? onChanged,
  // }) {
  //   return TextFormField(
  //     controller: controller,
  //     obscureText: obscure,
  //     onChanged: onChanged,
  //     validator: (value) {
  //       if (value == null || value.isEmpty) {
  //         return '$label is required';
  //       }
  //       return null;
  //     },
  //     style: GoogleFonts.montserrat(color: Colors.black),
  //     decoration: InputDecoration(
  //       hintText: " Enter Server Address",
  //       hintStyle: GoogleFonts.montserrat(
  //         fontSize: 14,
  //         fontWeight: FontWeight.w400,
  //         color: Colors.black.withOpacity(.4),
  //       ),
  //       prefixIcon: Container(
  //         padding: const EdgeInsets.only(left: 8, right: 6),
  //         decoration: BoxDecoration(
  //           border: Border(
  //             right: BorderSide(color: Colors.black.withOpacity(0.2), width: 1), // Divider
  //           ),
  //         ),
  //         child: Row(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Icon(HugeIcons.strokeRoundedServerStack01,
  //                 size: 20, color: Colors.black54),
  //             const SizedBox(width: 6),
  //             DropdownButtonHideUnderline(
  //               child: DropdownButton<String>(
  //                 value: selectedProtocol,
  //                 items: ['http://', 'https://']
  //                     .map(
  //                       (p) => DropdownMenuItem(
  //                     value: p,
  //                     child: Text(
  //                       p,
  //                       style: GoogleFonts.montserrat(
  //                         fontSize: 14,
  //                         fontWeight: FontWeight.w600,
  //                         color: Colors.black,
  //                       ),
  //                     ),
  //                   ),
  //                 )
  //                     .toList(),
  //                 onChanged: (value) {
  //                   setState(() {
  //                     selectedProtocol = value!;
  //                   });
  //                 },
  //                 icon: const Icon(Icons.keyboard_arrow_down,
  //                     size: 16, color: Colors.black54),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //       filled: true,
  //       fillColor: Colors.white,
  //       contentPadding: const EdgeInsets.symmetric(
  //         horizontal: 16,
  //         vertical: 14,
  //       ),
  //       border: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(12),
  //         borderSide: BorderSide.none,
  //       ),
  //     ),
  //   );
  // }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    bool obscure = false,
    Function(String)? onChanged,
    required LoginState state,
    required BuildContext context,
  }) {
    print(" state.loading${ state.loading}");
    return RawAutocomplete<String>(
      key: ValueKey(selectedProtocol),
      optionsBuilder: (textEditingValue) {
        final input = textEditingValue.text.toLowerCase();
        final filtered = _urlSuggestions
            .where((url) => url.toLowerCase().contains(input))
            .toSet()
            .toList();
        return filtered;
      },
      onSelected: (String selection) {
        controller.text = selection;
        context.read<LoginBloc>().add(UrlChanged(selectedProtocol + selection));
      },
      fieldViewBuilder: (context, fieldController, focusNode, onFieldSubmitted) {
        fieldController.text = controller.text;
        fieldController.selection = TextSelection.fromPosition(
          TextPosition(offset: fieldController.text.length),
        );
        return TextFormField(
          controller: fieldController,
          focusNode: focusNode,
          obscureText: obscure,
          validator: (value) => value == null || value.isEmpty ? '$label is required' : null,
          onChanged: (value) {
            controller.text = value;
            onChanged?.call(value);
          },
          style: GoogleFonts.manrope(
            color: Colors.black,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: " Enter Server Address",
            hintStyle: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.black.withOpacity(.4),
            ),
            prefixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 6),
                const Icon(
                  HugeIcons.strokeRoundedServerStack01,
                  size: 20,
                  color: Colors.black54,
                ),
                const SizedBox(width: 6),
                DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    value: selectedProtocol,
                    items: ['http://', 'https://']
                        .map(
                          (p) => DropdownMenuItem(
                        value: p,
                        child: Text(
                          p,
                          style: GoogleFonts.manrope(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedProtocol = value!;
                        _loadUrlHistory();
                      });
                    },
                    buttonStyleData: ButtonStyleData(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      height: 36,
                      width: MediaQuery.of(context).size.width * 0.23,
                    ),
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                      ),
                      offset: const Offset(0, -3),
                    ),
                    iconStyleData: const IconStyleData(
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: Colors.black54,
                      ),
                      iconSize: 18,
                      iconEnabledColor: Colors.black54,
                      openMenuIcon: Icon(
                        Icons.keyboard_arrow_up,
                        size: 16,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            suffixIcon: state.loading
                ? Padding(
              padding: const EdgeInsets.all(12.0),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.black54),
                ),
              ),
            )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.only(top: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return InkWell(
                    onTap: () => onSelected(option),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(
                        option,
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }



  // Widget _buildDropdown({
  //   required LoginState state,
  //   required BuildContext context,
  // }) {
  //   return DropdownButtonFormField<String>(
  //     value: state.selectedDatabase,
  //     onChanged: (db) => context.read<LoginBloc>().add(DatabaseSelected(db!)),
  //     validator: (value) {
  //       if (value == null || value.isEmpty) {
  //         return 'Please select a database';
  //       }
  //       return null;
  //     },
  //     items: state.databases
  //         .map((db) => DropdownMenuItem(value: db, child: Text(db)))
  //         .toList(),
  //     style: GoogleFonts.montserrat(color: Colors.black),
  //     decoration: InputDecoration(
  //       hintText: "Database",
  //       hintStyle: GoogleFonts.montserrat(
  //         fontSize: 14,
  //         color: Colors.black.withOpacity(.4),
  //         fontWeight: FontWeight.w400,
  //       ),
  //       filled: true,
  //       fillColor: Colors.grey.shade100,
  //       contentPadding: const EdgeInsets.symmetric(
  //         horizontal: 16,
  //         vertical: 14,
  //       ),
  //       border: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(12),
  //         borderSide: BorderSide.none,
  //       ),
  //     ),
  //   );
  // }
  Widget _buildDropdown({
    required LoginState state,
    required BuildContext context,
  }) {
    return DropdownButtonHideUnderline(
      child: DropdownButtonFormField2<String>(
        value: state.selectedDatabase,
        isExpanded: true,
        decoration: InputDecoration(
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 8, right: 4),
            child: Icon(
              HugeIcons.strokeRoundedDatabase,
              size: 18,
              color: Colors.black54,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 26,
            minHeight: 20,
          ),
          hintText: "Database",
          hintStyle: GoogleFonts.manrope(
            fontSize: 14,
            color: Colors.black.withOpacity(.8),
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),

        items: state.databases
            .map(
              (db) => DropdownMenuItem<String>(
            value: db,
            child: Text(
              db,
              style: GoogleFonts.manrope(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        )
            .toList(),
        onChanged: (db) => context.read<LoginBloc>().add(DatabaseSelected(db!)),

        // onChanged: (value) {
        //   setState(() => state.selectedDatabase = value);
        // },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a database';
          }
          return null;
        },
        dropdownStyleData: DropdownStyleData(
          maxHeight: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          offset: const Offset(0, -4),
        ),
        iconStyleData: const IconStyleData(
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black54),
        ),
      ),
    );
  }
}
