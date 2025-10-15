import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:odoo_manufacturing_app/Dashboard/pages/profile_form.dart';
import 'package:odoo_manufacturing_app/Dashboard/pages/settings.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:typed_data';

import '../../LoginPage/models/session_model.dart';
import '../../LoginPage/services/storage_service.dart';
import '../models/profile.dart';
import '../services/profile_service.dart';
import '../widgets/logout_dialog.dart';
import '../widgets/motion_provider.dart';
import 'dashboard_mo.dart';
import 'menus/switch_account.dart';

class Configuration extends StatefulWidget {
  final Uint8List? profileImageBytes;
  final String? userName;
  final String? mail;
  final Future<void> Function()? refreshProfile;

  const Configuration({
    super.key,
    required this.profileImageBytes,
    required this.userName,
    required this.mail,
    this.refreshProfile
  });

  @override
  State<Configuration> createState() => _ConfigurationState();
}

class _ConfigurationState extends State<Configuration> {
  late StorageService storageService;
  List<Profile> profiles = [];

  @override
  void initState() {
    super.initState();
    storageService = StorageService();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profileService = ProfileService();
    await profileService.initializeClient();
    profiles = await profileService.loadProfile();
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    return WillPopScope(
      onWillPop: () async {
        await widget.refreshProfile?.call();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(
              HugeIcons.strokeRoundedArrowLeft01,
              color: isDark ? Colors.white : Colors.black,
              size: 28,
            ),
            onPressed: () {
              Navigator.of(context).pop();
              widget.refreshProfile!();
            },
          ),
          title: Text(
            'Configuration',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          automaticallyImplyLeading: false,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(builder: (_) => const ProfileFormPage()),
                  // );
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => ProfileFormPage(refreshProfile: loadProfile),
                      transitionDuration: motionProvider.reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
                      reverseTransitionDuration: motionProvider.reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        if (motionProvider.reduceMotion) return child;
                        return FadeTransition(opacity: animation, child: child);
                      },
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC03355),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      // if (widget.profileImageBytes != null)
                      //   CircleAvatar(
                      //     radius: 30,
                      //     backgroundImage: MemoryImage(widget.profileImageBytes!),
                      //   )

                      // else
                      //   CircleAvatar(
                      //     radius: 30,
                      //     child: Icon(
                      //       Icons.person,
                      //       size: 30,
                      //       color: Colors.white,
                      //     ),
                      //     backgroundColor: Colors.grey,
                      //   ),
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: profiles.isNotEmpty && profiles.first.image != null
                            ? MemoryImage(base64Decode(profiles.first.image!))
                            : (widget.profileImageBytes != null
                            ? MemoryImage(widget.profileImageBytes!)
                            : null),
                        child: profiles.isEmpty && widget.profileImageBytes == null
                            ? const Icon(Icons.person, size: 30, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profiles.isNotEmpty
                                  ? (profiles.first.name ?? "Unknown")
                                  : (widget.userName ?? "Unknown"),
                              style: GoogleFonts.montserrat(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.mail ?? "Unknown",
                              style: GoogleFonts.manrope(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.settings,
                    color: (isDark ? Colors.grey[400]! : Colors.grey[600]!),
                  ),
                  title: Text(
                    "Settings",
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    "App preferences and sync options",
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => const SettingsPage(),
                        transitionDuration: motionProvider.reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
                        reverseTransitionDuration: motionProvider.reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          if (motionProvider.reduceMotion) return child;
                          return FadeTransition(opacity: animation, child: child);
                        },
                      ),
                    );
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(builder: (_) => const SettingsPage()),
                    // );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ExpansionTile(
                  leading: Icon(
                    Icons.switch_account,
                    color: (isDark ? Colors.grey[400]! : Colors.grey[600]!),
                  ),
                  title: Text(
                    'Switch Account',
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    "Manage and switch between accounts",
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  children: [
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: storageService.getAccounts(),
                      builder: (context, snapshot) {
                        final accounts = snapshot.data ?? [];

                        if (accounts.isEmpty) {
                          return Center(
                            child: Text(
                              "No accounts",
                              style: GoogleFonts.manrope(
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          );
                        }

                        final otherAccounts = accounts.where((user) {
                          return user['userId'] != profiles.first.id;
                        }).toList();

                        List<Widget> children = [];

                        if (otherAccounts.isNotEmpty) {
                          children.addAll(
                            otherAccounts.map((user) {
                              Uint8List? avatar;
                              if (user['image'] != null &&
                                  (user['image'] as String).isNotEmpty) {
                                try {
                                  avatar = base64Decode(user['image']);
                                } catch (_) {}
                              }

                              return Card(
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black.withOpacity(0.2),
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                color: isDark ? Color(0xFF1F1F1F) : Colors.white,
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundImage: avatar != null
                                        ? MemoryImage(avatar)
                                        : null,
                                    child: avatar == null
                                        ? const Icon(Icons.person)
                                        : null,
                                  ),
                                  title: Text(
                                    user['userName'] ?? "Unknown",
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                  subtitle: Text(
                                    user['userLogin'] ?? "",
                                    style: GoogleFonts.manrope(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 13,
                                      color: isDark
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                  ),
                                  trailing: TextButton(
                                    onPressed: () async {
                                      await switchAccount(user);
                                    },
                                    child: Text(
                                      "Switch",
                                      style: GoogleFonts.manrope(
                                        color: isDark
                                            ? Colors.white
                                            : Color(0xFFC03355),
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        }

                        children.add(
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder:
                                          (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          ) => const SwitchAccountScreen(),
                                      transitionDuration:
                                      motionProvider.reduceMotion
                                          ? Duration.zero
                                          : const Duration(milliseconds: 300),
                                      reverseTransitionDuration:
                                      motionProvider.reduceMotion
                                          ? Duration.zero
                                          : const Duration(milliseconds: 300),
                                      transitionsBuilder:
                                          (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          child,
                                          ) {
                                        if (motionProvider.reduceMotion)
                                          return child;
                                        return FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        );
                                      },
                                    ),
                                  );
                                  // Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(
                                  //     builder: (_) => const SwitchAccountScreen(),
                                  //   ),
                                  // );
                                },
                                icon: const Icon(
                                  HugeIcons.strokeRoundedUserAdd01,
                                ),
                                label: Text(
                                  "Add Account",
                                  style: GoogleFonts.manrope(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark
                                      ? Colors.white
                                      : Color(0xFFC03355),
                                  foregroundColor: isDark
                                      ? Colors.black
                                      : Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );

                        return Column(children: children);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Icon(Icons.logout, color: Color(0xFFD32F2F)),
                  title: Text(
                    "Logout",
                    style: GoogleFonts.inter(
                      color: Color(0xFFD32F2F),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    "Sign out from this device",
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) =>
                          LogoutDialog(storageService: storageService),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> switchAccount(Map<String, dynamic> user) async {
    final storageService = StorageService();
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    await storageService.saveSession(
      SessionModel(
        sessionId: user['sessionId'],
        userName: user['userName'],
        userLogin: user['userLogin'],
        userId: user['userId'],
        serverVersion: user['serverVersion'],
        userLang: user['userLang'],
        partnerId: user['partnerId'],
        userTimezone: user['userTimezone'],
        companyId: user['companyId'],
        companyName: user['companyName'],
        isSystem: user['isSystem'] ?? false,
      ),
    );

    await storageService.saveLoginState(
      isLoggedIn: true,
      database: user['database'],
      url: user['url'],
      password: user['password'],
    );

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
      // Navigator.pushAndRemoveUntil(
      //   context,
      //   MaterialPageRoute(builder: (_) => const DashboardMoPage()),
      //   (route) => false,
      // );
    }
  }
}
