import 'package:local_auth/local_auth.dart';
import 'package:odoo_rpc/odoo_rpc.dart';
import '../models/auth_model.dart';
import '../models/session_model.dart';

class AuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<AuthenticationResult> authenticateWithBiometrics() async {
    try {
      bool canCheck = await _auth.canCheckBiometrics;
      if (canCheck) {
        final success = await _auth.authenticate(
          localizedReason: 'Authenticate to access the app',
          options: const AuthenticationOptions(
            stickyAuth: true,
            biometricOnly: true,
          ),
        );
        return success
            ? AuthenticationResult.success
            : AuthenticationResult.failure;
      }
      return AuthenticationResult.unavailable;
    } catch (_) {
      return AuthenticationResult.error;
    } finally {
      await _auth.stopAuthentication();
    }
  }

  Future<SessionModel?> authenticateOdoo({
    required String url,
    required String database,
    required String username,
    required String password,
  }) async {
    try {
      final client = OdooClient(url);
      final session = await client.authenticate(database, username, password);

      if (session != null) {
        final userData = await client.callKw({
          'model': 'res.users',
          'method': 'read',
          'args': [
            [session.userId],
            ['company_id', 'groups_id'],
          ],
          'kwargs': {},
        });

        final serverVersion = session.serverVersion;
        print("serverVersionserverVersion$serverVersion");
        final int majorVersion = int.tryParse(serverVersion.split('.').first) ?? 0;

        print("majorVersionmajorVersion$majorVersion");

        // final bool isSystem = await client.callKw({
        //   'model': 'res.users',
        //   'method': 'has_group',
        //   'args': ['base.group_system'],
        //   'kwargs': {},
        // });
        bool isSystem = false;

        if (majorVersion >= 18) {
          // Odoo 18+ requires userId in args
          isSystem = await client.callKw({
            'model': 'res.users',
            'method': 'has_group',
            'args': [
              [session.userId],
              'base.group_system'
            ],
            'kwargs': {},
          });
        } else {
          // Odoo 17 and below
          isSystem = await client.callKw({
            'model': 'res.users',
            'method': 'has_group',
            'args': ['base.group_system'],
            'kwargs': {},
          });
        }

        return SessionModel(
          sessionId: session.id,
          userName: session.userName,
          userLogin: session.userLogin?.toString(),
          userId: session.userId,
          serverVersion: session.serverVersion,
          userLang: session.userLang,
          partnerId: session.partnerId,
          userTimezone: session.userTz,
          companyId: userData.isNotEmpty ? userData[0]['company_id'][0] : null,
          companyName: userData.isNotEmpty
              ? userData[0]['company_id'][1]
              : null,
          isSystem: isSystem,
        );
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }
}
