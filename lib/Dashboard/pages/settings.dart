import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../LoginPage/services/storage_service.dart';
import '../../main.dart';
import '../services/setting_service.dart';
import '../services/settings_storage_service.dart';
import '../widgets/app_web.dart';
import '../widgets/motion_provider.dart';
import '../widgets/theme_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool enableManufacturingDeadline = true;
  bool enableOrderDeadline = true;
  bool showOverviewSmartTab = true;
  bool showProductMoveSmartTab = true;
  bool showTraceabilitySmartTab = true;

  bool darkMode = false;
  bool reduceMotion = false;

  String language = "English (US)";
  String languageCode = "en_US";
  String currency = "United States dollar";
  String timezone = "Europe/Brussels";

  List<Map<String, dynamic>> _languages = [];
  List<Map<String, dynamic>> _currency = [];
  List<Map<String, dynamic>> _timezone = [];

  late StorageService storageService;
  late SettingsStorageService settingsStorageService;
  bool _isLanguageLoading = false;
  int? userId;

  @override
  void initState() {
    super.initState();
    storageService = StorageService();
    settingsStorageService = SettingsStorageService();
    // initializeSettingsStorage();
    settingsStorageService.initialize().then((_) {
      setState(() {
          userId = settingsStorageService.getInt('userId') ?? userId;
        language = settingsStorageService.getString('language') ?? language;
        currency = settingsStorageService.getString('currency') ?? currency;
        timezone = settingsStorageService.getString('timezone') ?? timezone;
      });
      _initializeOdooClient();
    });
  }

  Future<void> _initializeOdooClient() async {
    print("userIduserIduserId$userId");
    final settingService = SettingService();
    await settingService.initializeClient();
    await loadLanguageAndRegion(settingService);
  }

  Future<void> loadLanguageAndRegion(settingService) async {
    setState(() => _isLanguageLoading = true);

    try {
      final languages = await settingService.fetchLanguage();
      final currency = await settingService.fetchCurrency();
      final timezone = await settingService.fetchTimezones();

      if (languages != null && currency != null) {
        setState(() {
          _languages = List<Map<String, dynamic>>.from(languages);
          _currency = List<Map<String, dynamic>>.from(currency);
          _timezone = List<Map<String, dynamic>>.from(timezone);
        });
      }
    } catch (e) {
      print('Error loading language and currency: $e');
    } finally {
      setState(() => _isLanguageLoading = false);
    }
  }

  Future<int> getCacheSize() async {
    Directory cacheDir = await getTemporaryDirectory();
    return _getTotalSizeOfFilesInDir(cacheDir);
  }

  Future<int> _getTotalSizeOfFilesInDir(final FileSystemEntity file) async {
    if (file is File) {
      return await file.length();
    }
    if (file is Directory) {
      final List<FileSystemEntity> children = file.listSync();
      int total = 0;
      for (final child in children) {
        total += await _getTotalSizeOfFilesInDir(child);
      }
      return total;
    }
    return 0;
  }

  Future<void> clearCache() async {
    Directory cacheDir = await getTemporaryDirectory();
    await _deleteDir(cacheDir);
  }

  Future<void> _deleteDir(FileSystemEntity file) async {
    if (file is Directory) {
      final List<FileSystemEntity> children = file.listSync();
      for (final child in children) {
        await _deleteDir(child);
      }
    }
    try {
      await file.delete();
    } catch (_) {}
  }

  Future<void> initializeSettingsStorage() async {
    await settingsStorageService.initialize();
    setState(() {
      enableManufacturingDeadline =
          settingsStorageService.getBool('enableManufacturingDeadline') ?? true;

      enableOrderDeadline =
          settingsStorageService.getBool('enableOrderDate') ?? true;

      showOverviewSmartTab =
          settingsStorageService.getBool('showOverviewSmartTab') ?? true;

      showProductMoveSmartTab =
          settingsStorageService.getBool('showProductMoveSmartTab') ?? true;

      showTraceabilitySmartTab =
          settingsStorageService.getBool('showTraceabilitySmartTab') ?? true;

      darkMode = settingsStorageService.getBool('darkMode') ?? false;
      reduceMotion = settingsStorageService.getBool('reduceMotion') ?? false;
    });
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    final currencyDisplayKey = 'full_name';

// Remove duplicates
    final uniqueCurrencyItems = _currency
        .map((e) => e[currencyDisplayKey].toString())
        .toSet() // remove duplicates
        .map((e) => {currencyDisplayKey: e}) // wrap back into map
        .toList();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            HugeIcons.strokeRoundedArrowLeft01,
            color: isDark ? Colors.white : Colors.black,
            size: 28,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            // letterSpacing: 0.5,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: isDark ? Colors.white : Color(0xFFC03355),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.dark_mode_outlined,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dark Mode',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.normal,
                                fontSize: 15,

                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            Text(
                              'Switch between light and dark themes',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.normal,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      FlutterSwitch(
                        width: 60,
                        activeColor: isDark
                            ? Colors.grey[400]!
                            : const Color(0xFFC03355),
                        inactiveColor: isDark ? Colors.black : Colors.white,
                        value: Provider
                            .of<ThemeProvider>(context)
                            .isDarkMode,
                        onToggle: (value) async {
                          Provider.of<ThemeProvider>(
                            context,
                            listen: false,
                          ).toggleTheme(value);
                          await settingsStorageService.setBool(
                            'darkMode',
                            value,
                          );
                        },
                        activeToggleColor: isDark ? Colors.black : Colors.white,
                        inactiveToggleColor: isDark
                            ? Colors.grey[400]!
                            : const Color(0xFFC03355),
                        showOnOff: false,
                        switchBorder: Border.all(
                          color: isDark
                              ? Colors.grey[400]!
                              : const Color(0xFFC03355),
                          width: 1.5,
                        ),
                        borderRadius: 30.0,
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.visibility_off,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reduce Motion',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.normal,
                                fontSize: 15,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            Text(
                              'Minimize animations and motion effect',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.normal,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      FlutterSwitch(
                        width: 60,
                        activeColor: isDark
                            ? Colors.grey[400]!
                            : const Color(0xFFC03355),
                        inactiveColor: isDark ? Colors.black : Colors.white,
                        value: Provider
                            .of<MotionProvider>(
                          context,
                        )
                            .reduceMotion,
                        onToggle: (val) async {
                          Provider.of<MotionProvider>(
                            context,
                            listen: false,
                          ).setReduceMotion(val);
                          await settingsStorageService.setBool(
                            'reduceMotion',
                            val,
                          );
                        },
                        activeToggleColor: isDark ? Colors.black : Colors.white,
                        inactiveToggleColor: isDark
                            ? Colors.grey[400]!
                            : const Color(0xFFC03355),
                        showOnOff: false,
                        switchBorder: Border.all(
                          color: isDark
                              ? Colors.grey[400]!
                              : const Color(0xFFC03355).withOpacity(0.7),
                          width: 1.5,
                        ),
                        borderRadius: 30.0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Container(
          //   padding: const EdgeInsets.all(16),
          //   margin: const EdgeInsets.only(bottom: 16),
          //   decoration: BoxDecoration(
          //     color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
          //     borderRadius: BorderRadius.circular(12),
          //     boxShadow: [
          //       BoxShadow(
          //         color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.1),
          //         blurRadius: 4,
          //         offset: const Offset(0, 2),
          //       ),
          //     ],
          //   ),
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       Text(
          //         'Manufacturing Orders',
          //         style: GoogleFonts.montserrat(
          //           fontWeight: FontWeight.w600,
          //           fontSize: 18,
          //           color: isDark ? Colors.white : Colors.black,
          //         ),
          //       ),
          //       buildSwitch(
          //         title: 'Enable Manufacturing Deadline',
          //         subtitle:
          //             'Require a deadline for each manufacturing order to improve scheduling',
          //         value: enableManufacturingDeadline,
          //         onToggle: (value) async {
          //           setState(() => enableManufacturingDeadline = value);
          //           await settingsStorageService.setBool(
          //             'enableManufacturingDeadline',
          //             value,
          //           );
          //         },
          //       ),
          //
          //       buildSwitch(
          //         title: 'Enable Order Date',
          //         subtitle:
          //             'Display the order date for each manufacturing order',
          //         value: enableOrderDeadline,
          //         onToggle: (value) async {
          //           setState(() => enableOrderDeadline = value);
          //           await settingsStorageService.setBool(
          //             'enableOrderDate',
          //             value,
          //           );
          //         },
          //       ),
          //
          //       buildSwitch(
          //         title: 'Show Overview Smart Tab',
          //         subtitle:
          //             'Display the Overview tab for quick access to key manufacturing info',
          //         value: showOverviewSmartTab,
          //         onToggle: (value) async {
          //           setState(() => showOverviewSmartTab = value);
          //           await settingsStorageService.setBool(
          //             'showOverviewSmartTab',
          //             value,
          //           );
          //         },
          //       ),
          //
          //       buildSwitch(
          //         title: 'Show Product Move Smart Tab',
          //         subtitle:
          //             'Enable the Product Move tab to track material movements in manufacturing',
          //         value: showProductMoveSmartTab,
          //         onToggle: (value) async {
          //           setState(() => showProductMoveSmartTab = value);
          //           await settingsStorageService.setBool(
          //             'showProductMoveSmartTab',
          //             value,
          //           );
          //         },
          //       ),
          //
          //       buildSwitch(
          //         title: 'Show Traceability Smart Tab',
          //         subtitle:
          //             'Enable the Traceability tab to track products and components in production',
          //         value: showTraceabilitySmartTab,
          //         onToggle: (value) async {
          //           setState(() => showTraceabilitySmartTab = value);
          //           await settingsStorageService.setBool(
          //             'showTraceabilitySmartTab',
          //             value,
          //           );
          //         },
          //       ),
          //     ],
          //   ),
          // ),

          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with refresh button
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Language & Region',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: isDark ? Colors.white : Color(0xFFC03355),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.refresh,
                        color: isDark ? Colors.grey[300] : Colors.grey[600],
                        size: 20,
                      ),
                      onPressed: () async {
                        setState(
                              () => _isLanguageLoading = true,
                        ); // show loading if needed
                        try {
                          final settingService = SettingService();
                          await loadLanguageAndRegion(settingService); // reload data from Odoo
                          // Optional: reset selected values to defaults if you want
                          setState(() {
                            language =
                                settingsStorageService.getString('language') ??
                                    language;
                            currency =
                                settingsStorageService.getString('currency') ??
                                    currency;
                            timezone =
                                settingsStorageService.getString('timezone') ??
                                    timezone;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Language & Region refreshed'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to refresh: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        } finally {
                          setState(() => _isLanguageLoading = false);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildDropdownTile(
                  icon: HugeIcons.strokeRoundedTranslate,
                  title: 'Language',
                  subtitle: 'Select your preferred language',
                  value: language,
                  items: _languages,
                  displayKey: 'name',
                  onChanged: (selectedName) async {
                    if (selectedName != null) {
                      try {
                        final selectedLang = _languages.firstWhere(
                              (lang) => lang['name'] == selectedName,
                          orElse: () => {},
                        );

                        if (selectedLang != null) {
                          final selectedCode = selectedLang['code'];
                          setState(() => language = selectedName);
                          await settingsStorageService.setString(
                            'language',
                            selectedName,
                          );

                          final updatedValue = {
                            'lang': selectedCode,
                            'tz': timezone,
                          };
                          final settingService = SettingService();
                          print("objectobject$userId");
                          await settingService.updateLanguage(
                            userId!,
                            updatedValue,
                          );
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Language updated successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        print("sssssssssssssssssssssss$e");
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Failed to update language. Please try again later.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
                ),

                _buildDropdownTile(
                  icon: HugeIcons.strokeRoundedDollar01,
                  title: 'Currency',
                  subtitle: 'Default currency for transactions',
                  value: currency,
                  items: uniqueCurrencyItems,
                  displayKey: 'full_name',
                  onChanged: (selected) async {
                    if (selected != null) {
                      try {
                        setState(() => currency = selected);
                        await settingsStorageService.setString(
                          'currency',
                          selected,
                        );

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Currency updated successfully'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Failed to update currency. Please try again later.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
                ),

                _buildDropdownTile(
                  icon: HugeIcons.strokeRoundedClock01,
                  title: 'Timezone',
                  subtitle: 'Your local timezone',
                  value: timezone,
                  // make sure this exactly matches one of the items' 'name'
                  items: _timezone,
                  displayKey: 'name',
                  onChanged: (selectedName) async {
                    if (selectedName != null) {
                      try {
                        // Find the timezone object by name
                        final selectedTz = _timezone.firstWhere(
                              (tz) => tz['name'] == selectedName,
                          orElse: () => {},
                        );

                        if (selectedTz != null) {
                          final selectedCode =
                          selectedTz['code']; // like "America/Santiago"
                          setState(() => timezone = selectedName);
                          await settingsStorageService.setString(
                            'timezone',
                            selectedName,
                          );

                          final updatedValue = {
                            'lang': languageCode, // keep your language code
                            'tz': selectedCode, // send proper timezone code
                          };
                          final settingService = SettingService();

                          await settingService.updateLanguage(
                            userId!,
                            updatedValue,
                          );
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Timezone updated successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        }
                      } catch (e) {
                        // Show error message
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Failed to update language. Please try again later.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data & Storage',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: isDark ? Colors.white : Color(0xFFC03355),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.delete_sweep_outlined,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  title: Text(
                    'Clear Cache',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: FutureBuilder<int>(
                    future: getCacheSize(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return Text('Calculating...');
                      final sizeInMB = (snapshot.data! / (1024 * 1024))
                          .toStringAsFixed(2);
                      return Text(
                        sizeInMB == '0.00'
                            ? 'No cache data'
                            : '$sizeInMB MB • Free up space by clearing temporary data',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.normal,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      );
                    },
                  ),
                  onTap: () async {
                    await clearCache();
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cache cleared successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Help & Support',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: isDark ? Colors.white : Color(0xFFC03355),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    HugeIcons.strokeRoundedHelpCircle,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  title: Text(
                    'Odoo Help Center',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Documentation, guides and resources',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  onTap: () => _launchUrl("https://www.odoo.com/documentation"),
                ),
                ListTile(
                  leading: Icon(
                    HugeIcons.strokeRoundedCustomerSupport,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  title: Text(
                    'Odoo Support',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Create a ticket with Odoo Support',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  onTap: () => _launchUrl("https://www.odoo.com/help"),
                ),
                ListTile(
                  leading: Icon(
                    HugeIcons.strokeRoundedUserGroup,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  title: Text(
                    'Odoo Community Forum',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Ask the community for help',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  onTap: () => _launchUrl("https://www.odoo.com/forum/help-1"),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: isDark ? Colors.white : Color(0xFFC03355),
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.language,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  title: Text(
                    'Visit Website',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'www.cybrosys.com',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  onTap: () => _launchUrl("https://www.cybrosys.com"),
                ),
                ListTile(
                  leading: Icon(
                    Icons.email,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  title: Text(
                    'Contact Us',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'info@cybrosys.com',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  onTap: () => _launchUrl("mailto:info@cybrosys.com"),
                ),
                ListTile(
                  leading: Icon(
                    Icons.apps,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  title: Text(
                    'More Apps',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'View our other apps on Play Store',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.normal,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  onTap: () =>
                      _launchUrl(
                        "https://play.google.com/store/apps/developer?id=Cybrosys",
                      ),
                ),
                const SizedBox(height: 12),
                Divider(color: isDark ? Colors.grey[800] : Colors.grey[200]),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Follow Us',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: isDark ? Colors.white : Color(0xFFC03355),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [

                    _buildSocialButton(
                      context,
                      'assets/facebook.png',
                      const Color(0xFF1877F2),
                          () =>
                          _launchUrlSmart(
                            'https://www.facebook.com/cybrosystechnologies',
                            title: 'Facebook',
                          ),
                    ),
                    _buildSocialButton(
                      context,
                      'assets/linkedin.png',
                      const Color(0xFF0077B5),
                          () =>
                          _launchUrlSmart(
                            'https://www.linkedin.com/company/cybrosys/',
                            title: 'LinkedIn',
                          ),
                    ),
                    _buildSocialButton(
                      context,
                      'assets/instagram.png',
                      const Color(0xFFE4405F),
                          () =>
                          _launchUrlSmart(
                            'https://www.instagram.com/cybrosystech/',
                            title: 'Instagram',
                          ),
                    ),
                    _buildSocialButton(
                      context,
                      'assets/youtube.png',
                      const Color(0xFFFF0000),
                          () =>
                          _launchUrlSmart(
                            'https://www.youtube.com/channel/UCKjWLm7iCyOYINVspCSanjg',
                            title: 'YouTube',
                          ),
                    ),
                    const Divider(height: 32),
                  ],
                ),

                const SizedBox(height: 20),
                Center(
                  child: Text(
                    '© ${DateTime
                        .now()
                        .year} Cybrosys Technologies',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDark ? Colors.white : Color(0xFFC03355),
                      fontWeight: FontWeight.normal,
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

  Widget _buildSocialButton(BuildContext context,
      String assetPath,
      Color underlineColor,
      VoidCallback onPressed,) {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;
    final textSecondary = isDark ? Colors.grey[400] : Colors.grey[600];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(.2)
                : Color(0xFFC03355).withOpacity(0.1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: IconButton(
            onPressed: onPressed,
            icon: Image.asset(
              assetPath,
              width: 24,
              height: 24,
              color: isDark ? Colors.white : null, // optional tint
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 48,
          height: 3,
          decoration: BoxDecoration(
            color: underlineColor,
            borderRadius: BorderRadius.circular(1.5),
          ),
        ),
      ],
    );
  }

  Future<void> _launchUrlSmart(String url, {String? title}) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _openInAppWebPage(uri, title: title);
    }
  }

  Future<void> _openInAppWebPage(Uri url, {String? title}) async {
    final motionProvider = Provider.of<MotionProvider>(context, listen: false);

    if (!mounted) return;
    try {
      // Navigator.of(context).push(
      //   MaterialPageRoute(
      //     builder: (_) => InAppWebPage(url: url, title: title),
      //   ),
      // );
      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              InAppWebPage(url: url, title: title),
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
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open page: ${e.toString()}')),
      );
    }
  }

  Widget _buildOptionTile(BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required DateTime lastUpdated,
    required VoidCallback onTap,
  }) {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Icon(icon, color: isDark ? Colors.grey[400] : Colors.grey[600]),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.normal,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.normal,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Last updated • ${_formatDate(lastUpdated)}',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: isDark ? Colors.grey[500] : Colors.grey[500],
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.normal,
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          Icon(
            Icons.keyboard_arrow_down,
            size: 18,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ],
      ),
      onTap: onTap,
    );
  }

  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day
        .toString().padLeft(2, '0')}";
  }

  Widget _buildDropdownTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String? value,
    required List<Map<String, dynamic>> items,
    required String displayKey,
    required ValueChanged<String?> onChanged,
  }) {
    final isDark = Theme
        .of(context)
        .brightness == Brightness.dark;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      leading: Icon(icon, color: isDark ? Colors.grey[400] : Colors.grey[600]),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.normal,
          fontSize: 15,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.normal,
          color: isDark ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120), // adjust max width
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200],
            borderRadius: BorderRadius.circular(6),
          ),
          child: DropdownButton<String>(
            value: value,
            items: items.map((item) {
              final itemValue = item[displayKey].toString();
              return DropdownMenuItem<String>(
                value: itemValue,
                child: Text(
                  itemValue,
                  overflow: TextOverflow.ellipsis, // prevent overflow text
                  style: GoogleFonts.inter(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 12,
                  ),
                ),
              );
            }).toList(),
            onChanged: onChanged,
            underline: const SizedBox(),
            dropdownColor: isDark ? Color(0xFF1F1F1F) : Colors.white,
            isDense: true,
            isExpanded: true, // ensure it uses available width
          ),
        ),
      ),
    );
  }

  Future<String?> _pickOption(List<String> options, String current) async {
    return showDialog<String>(
      context: navigatorKey.currentContext!,
      builder: (context) =>
          SimpleDialog(
            title: Text('Select'),
            children: options
                .map(
                  (e) =>
                  SimpleDialogOption(
                    child: Text(e),
                    onPressed: () => Navigator.pop(context, e),
                  ),
            )
                .toList(),
          ),
    );
  }
}