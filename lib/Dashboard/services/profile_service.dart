import 'dart:convert';
import 'package:odoo_rpc/odoo_rpc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

class ProfileService {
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

  Future<List<Profile>> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;

      if (_client == null) {
        await initializeClient();
      }

      final response = await _client?.callKw({
        'model': 'res.users',
        'method': 'search_read',
        'args': [
          [
            ['id', '=', userId],
          ],
        ],
        'kwargs': {
          'fields': [
            'id',
            'name',
            'phone',
            'email',
            'contact_address',
            'company_id',
            'street',
            'street2',
            'state_id',
            'country_id',
            'image_1920',
            'mobile',
            'website',
            'function',
          ],
        },
      });

      final profileItems = response is List ? response : [];

      print("Profile: $profileItems");

      return profileItems.map((item) => Profile.fromJson(item)).toList();
    } catch (e) {
      print("Error in loadProfile: $e");
      return [];
    }
  }

  Future<bool> updateUserProfile(Map<String, dynamic> data) async {
    print("datassssssssssss$data");
    try {
      final result = await _client?.callKw({
        'model': 'res.users',
        'method': 'write',
        'args': [
          [userId],
          data,
        ],
        'kwargs': {},
      });
      print("resultsssssssssssssss$result");
      return result == true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  Future<bool> updateUserAddress(Map<String, dynamic> data) async {
    print("datassssssssssss$data");
    try {
      final result = await _client?.callKw({
        'model': 'res.users',
        'method': 'write',
        'args': [
          [userId],
          data,
        ],
        'kwargs': {},
      });
      print("resultsssssssssssssss$result");
      return result == true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchCountries() async {
    try {
      final result = await _client?.callKw({
        'model': 'res.country',
        'method': 'search_read',
        'args': [
          [], // No filter: fetch all countries
        ],
        'kwargs': {
          'fields': ['id', 'name'], // Only return needed fields
        },
      });

      print("Countries fetched: $result");

      if (result is List) {
        return List<Map<String, dynamic>>.from(result);
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching countries: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchStates() async {
    try {
      final result = await _client?.callKw({
        'model': 'res.country.state',
        'method': 'search_read',
        'args': [
          [], // No filter: fetch all states
        ],
        'kwargs': {
          'fields': ['id', 'name'], // Only return required fields
        },
      });

      print("States fetched: $result");

      if (result is List) {
        return List<Map<String, dynamic>>.from(result);
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching states: $e');
      return [];
    }
  }
}
