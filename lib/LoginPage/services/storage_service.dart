import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import '../models/session_model.dart';

class StorageService {
  Future<void> saveSession(SessionModel session) async {
    print("sdfghjkewwwwwwwwww$session");
    print("sdfghjkewwwwwwwwww${session.userTimezone}");
    print(SharedPreferences.getInstance());
    final prefs = await SharedPreferences.getInstance();
    print("prefs$prefs");
    await prefs.setString('userName', session.userName ?? '');
    await prefs.setString('userLogin', session.userLogin ?? '');
    await prefs.setInt('userId', session.userId ?? 0);
    await prefs.setString('sessionId', session.sessionId);
    await prefs.setString('serverVersion', session.serverVersion ?? '');
    await prefs.setString('userLang', session.userLang ?? '');
    await prefs.setInt('partnerId', session.partnerId ?? 0);
    await prefs.setString('userTimezone', session.userTimezone ?? '');
    await prefs.setInt('companyId', session.companyId ?? 1);
    await prefs.setString('company_name', session.companyName ?? '');
    await prefs.setBool('isSystem', session.isSystem);
  }

  Future<void> saveLoginState({
    required bool isLoggedIn,
    required String database,
    required String url,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', isLoggedIn);
    await prefs.setString('selectedDatabase', database);
    await prefs.setString('url', url);
    await prefs.setString('pass', password);
  }

  Future<Map<String, dynamic>> getLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'isLoggedIn': prefs.getBool('isLoggedIn') ?? false,
      'useLocalAuth': prefs.getBool('useLocalAuth') ?? false,
      'selectedDatabase': prefs.getString('selectedDatabase') ?? '',
      'url': prefs.getString('url') ?? '',
      'password': prefs.getString('pass') ?? '',
    };
  }

  static const _accountsKey = 'loggedInAccounts';

  // Future<void> saveAccount(Map<String, dynamic> account) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final accounts = await getAccounts();
  //   accounts.removeWhere((a) => a['userLogin'] == account['userLogin']);
  //   accounts.add(account);
  //   await prefs.setString(_accountsKey, jsonEncode(accounts));
  // }

  Future<void> saveAccount(Map<String, dynamic> account) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = await getAccounts();

    // Remove if already exists (avoid duplicates)
    accounts.removeWhere((a) => a['userLogin'] == account['userLogin']);

    // Ensure image key exists
    if (!account.containsKey('image')) {
      account['image'] = '';
    }

    accounts.add(account);

    await prefs.setString(_accountsKey, jsonEncode(accounts));
  }


  Future<List<Map<String, dynamic>>> getAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final accountsJson = prefs.getString(_accountsKey);
    if (accountsJson == null) return [];
    final decoded = jsonDecode(accountsJson) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> clearAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accountsKey);
  }
}
