import 'dart:convert';
import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

class SettingService {
  OdooClient? _client;
  int? userId;
  int? companyId;
  String url = '';

  Future<void> initializeClient() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getInt('userId') ?? 0;
    url = prefs.getString('url') ?? '';
    final db = prefs.getString('selectedDatabase') ?? '';
    final sessionId = prefs.getString('sessionId') ?? '';
    final serverVersion = prefs.getString('serverVersion') ?? '';
    final userLang = prefs.getString('userLang') ?? '';
    companyId = prefs.getInt('companyId') ?? 1;
    final allowedCompaniesStringList =
        prefs.getStringList('allowedCompanies') ?? [];

    if (url.isEmpty || db.isEmpty || sessionId.isEmpty) {
      throw Exception('URL, database, or session details not set');
    }

    final allowedCompanies = allowedCompaniesStringList
        .map((jsonString) => Company.fromJson(jsonDecode(jsonString)))
        .toList();

    final session = OdooSession(
      id: sessionId,
      userId: userId ?? 0,
      partnerId: prefs.getInt('partnerId') ?? 0,
      userLogin: prefs.getString('userLogin') ?? '',
      userName: prefs.getString('userName') ?? '',
      userLang: userLang,
      userTz: prefs.getString('userTimezone') ?? '',
      isSystem: prefs.getBool('isSystem') ?? false,
      dbName: db,
      serverVersion: serverVersion,
      companyId: companyId ?? 1,
      allowedCompanies: allowedCompanies,
    );

    _client = OdooClient(url, sessionId: session);
    print("_clientasdfghjk${session.userTz}");
  }


  Future<List<dynamic>?> fetchLanguage() async {
    try {
      final languageDetails = await _client?.callKw({
        'model': 'res.lang',
        'method': 'search_read',
        'args': [
          [
            ['active', '=', true],
          ],
        ],
        'kwargs': {
          'fields': ['code', 'name', 'iso_code', 'direction'],
          'order': 'name',
        },
      });
      print("languageDetailslanguageDetails$languageDetails");

      return languageDetails?.isNotEmpty == true ? languageDetails : null;
    } catch (e) {
      print('Error fetching languages: $e');
      return null;
    }
  }

  Future<List<dynamic>?> fetchCurrency() async {
    try {
      final languageDetails = await _client?.callKw({
        'model': 'res.currency',
        'method': 'search_read',
        'args': [
          [['active', '=', true]],
          ['name', 'full_name', 'symbol', 'position', 'rounding'],
        ],
        'kwargs': {'order': 'name'},
      });
      print("languageDetailslanguageDetails$languageDetails");

      return languageDetails?.isNotEmpty == true ? languageDetails : null;
    } catch (e) {
      print('Error fetching languages: $e');
      return null;
    }
  }

  List<Map<String, dynamic>> _availableTimezones = [];

  Future<List<Map<String, dynamic>>> fetchTimezones() async {
    try {
      final result = await _client?.callKw({
        'model': 'res.users',
        'method': 'fields_get',
        'args': [
          ['tz'],
        ],
        'kwargs': {
          'attributes': ['selection', 'string'],
        },
      });

      final tzField = (result != null) ? result['tz'] as Map<String, dynamic>? : null;
      final selection = tzField != null ? tzField['selection'] as List<dynamic>? : null;

      List<Map<String, dynamic>> timezones = [];

      if (selection != null && selection.isNotEmpty) {
        timezones = selection.map<Map<String, dynamic>>((item) {
          // item is expected to be [code, name]
          if (item is List && item.length >= 2) {
            return {'code': item[0].toString(), 'name': item[1].toString()};
          }
          return {'code': item.toString(), 'name': item.toString()};
        }).toList();
      }

      // Fallback if server returns nothing
      if (timezones.isEmpty) {
        timezones = [
          {'code': 'UTC', 'name': 'UTC'},
          {'code': 'Europe/Brussels', 'name': 'Europe/Brussels'},
          {'code': 'Asia/Kolkata', 'name': 'Asia/Kolkata'},
          {'code': 'America/New_York', 'name': 'America/New_York'},
        ];
      }

      _availableTimezones = timezones; // save locally if needed

      return timezones;
    } catch (e) {

      // fallback common timezones
      _availableTimezones = [
        {'code': 'UTC', 'name': 'UTC'},
        {'code': 'America/New_York', 'name': 'Eastern Time (US & Canada)'},
        {'code': 'America/Chicago', 'name': 'Central Time (US & Canada)'},
        {'code': 'America/Denver', 'name': 'Mountain Time (US & Canada)'},
        {'code': 'America/Los_Angeles', 'name': 'Pacific Time (US & Canada)'},
        {'code': 'Europe/London', 'name': 'London'},
        {'code': 'Europe/Paris', 'name': 'Paris'},
        {'code': 'Europe/Berlin', 'name': 'Berlin'},
        {'code': 'Asia/Tokyo', 'name': 'Tokyo'},
        {'code': 'Asia/Shanghai', 'name': 'Shanghai'},
        {'code': 'Asia/Kolkata', 'name': 'Mumbai, Kolkata, New Delhi'},
        {'code': 'Asia/Dubai', 'name': 'Dubai'},
        {'code': 'Australia/Sydney', 'name': 'Sydney'},
      ];
      return _availableTimezones;
    } finally {
    }
  }

  Future<void>updateLanguage(int id, updatedValue) async{
    print("updatedValueupdatedValue$updatedValue");
    try {
      final languageDetails = await _client?.callKw({
        'model': 'res.users',
        'method': 'write',
        'args': [
          id,
          updatedValue
        ],
        'kwargs': {},
      });
      print("languageDetailslanguageDetails$languageDetails");
    } catch (e) {
      print('Error fetching languages: $e');
      return null;
    }
  }
}
