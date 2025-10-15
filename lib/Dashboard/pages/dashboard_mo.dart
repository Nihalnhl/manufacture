import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:odoo_manufacturing_app/Dashboard/models/profile.dart';
import 'package:odoo_manufacturing_app/Dashboard/pages/profile_form.dart';
import 'package:odoo_manufacturing_app/Dashboard/pages/settings.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../LoginPage/models/session_model.dart';
import '../../LoginPage/services/storage_service.dart';
import '../../MO/pages/MoList/pages/mo_list.dart';
import '../../Scrap/pages/scrap_list_page.dart';
import '../../WorkOrders/pages/work_order_list_page.dart';
import '../../service/background_service.dart';
import '../services/profile_service.dart';
import 'package:share_plus/share_plus.dart';

import '../widgets/motion_provider.dart';
import 'configuration.dart';
import 'menus/switch_account.dart';

class DashboardMoPage extends StatefulWidget {
  const DashboardMoPage({super.key});

  @override
  State<DashboardMoPage> createState() => _DashboardMoPageState();
}

class _DashboardMoPageState extends State<DashboardMoPage> {
  int _currentIndex = 0;
  late StorageService storageService;
  List<Profile> profiles = [];
  String profileImageUrl = '';
  final List<Widget> _pages = const [
    MOListPage(),
    WorkOrderListPage(),
    ScrapListPage(),
  ];
  Uint8List? profileImageBytes;
  String mail = 'Unknown';
  String userName = 'Unknown';
  List<dynamic> loggedInUsers = [];

  final List<String> _titles = const [
    "Manufacturing Orders",
    "Work Orders",
    "Scrap Items",
  ];

  @override
  void initState() {
    super.initState();
    storageService = StorageService();
    loadProfile();
  }

  Future<void> loadProfile() async {
    await BackgroundService.initializeService();
    final prefs = await SharedPreferences.getInstance();
    final profileService = ProfileService();
    await profileService.initializeClient();
    profiles = await profileService.loadProfile();

    final storedAccounts = await storageService.getAccounts();
    setState(() {
      loggedInUsers = storedAccounts;
    });

    if (profiles.isNotEmpty) {
      final profile = profiles.first;
      final base64Image = profile.image;

      mail = profile.mail;
      userName = profile.name;

      final loginStatus = await storageService.getLoginStatus();
      final currentAccounts = await storageService.getAccounts();

      final existing = currentAccounts.firstWhere(
        (a) => a['userId'] == profile.id,
        orElse: () => {},
      );

      final accountWithImage = {...existing, 'image': base64Image};

      await storageService.saveAccount(accountWithImage);

      if (base64Image.isNotEmpty) {
        Uint8List imageBytes = base64Decode(base64Image);
        setState(() {
          profileImageBytes = imageBytes;
        });
      }
    }
  }

  void _onDrawerItemSelected(String choice) {
    Navigator.pop(context);
    switch (choice) {
      case 'About':
        showAboutDialog(
          context: context,
          applicationName: 'Odoo Manufacturing App',
          applicationVersion: '1.0.0',
          applicationIcon: const Icon(Icons.factory, size: 50),
          children: [
            const Text(
              'This app manages Manufacturing Orders, Work Orders, and Scrap Items.',
            ),
          ],
        );
        break;
      case 'Feedback':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback option clicked')),
        );
        break;
      case 'Share':
        Share.share(
          'Check out this amazing Odoo Manufacturing App! Download it here: [link]',
        );
        break;
      case 'Copy this App':
        Clipboard.setData(const ClipboardData(text: 'Odoo Manufacturing App'));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('App name copied to clipboard')),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_currentIndex],
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: isDark ? Colors.white : Colors.black,
            // color: isDark ? Colors.white : Color(0xFFBB2649),
          ),
        ),
        automaticallyImplyLeading: false,
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => Configuration(
                    refreshProfile: loadProfile,
                    profileImageBytes: profileImageBytes,
                    userName: userName.isNotEmpty ? userName : "Unknown",
                    mail: mail.isNotEmpty ? mail : "Unknown",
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
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (_) => Configuration(
              //       profileImageBytes: profileImageBytes,
              //       userName: userName.isNotEmpty ? userName : "Unknown",
              //       mail: mail.isNotEmpty ? mail : "Unknown",
              //     ),
              //   ),
              // );
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                backgroundImage: profileImageBytes != null
                    ? MemoryImage(profileImageBytes!)
                    : null,
                child: profileImageBytes == null
                    ? const Icon(Icons.person, color: Colors.grey)
                    : null,
              ),
            ),
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: isDark ? Colors.white : const Color(0xFFC03355),
        unselectedItemColor: isDark ? Colors.grey[700] : Colors.grey,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.normal,
        ),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.factory), label: 'MO',),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Work Order'),
          BottomNavigationBarItem(icon: Icon(Icons.delete), label: 'Scrap'),
        ],
      ),
    );
  }

  Future<void> switchAccount(Map<String, dynamic> user) async {
    final storageService = StorageService();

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
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        ),
            (route) => false,
      );
    }

    // if (context.mounted) {
    //   Navigator.pushAndRemoveUntil(
    //     context,
    //     MaterialPageRoute(builder: (_) => const DashboardMoPage()),
    //     (route) => false,
    //   );
    // }
  }
}
