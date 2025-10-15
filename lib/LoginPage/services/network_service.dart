import 'package:odoo_rpc/odoo_rpc.dart';

class NetworkService {
  Future<List<String>> fetchDatabaseList(String url) async {
    try {
      final client = OdooClient(url);
      final response = await client.callRPC('/web/database/list', 'call', {});
      return (response as List<dynamic>).cast<String>();
    } catch (e) {
      throw Exception('Error fetching database list: $e');
    }
  }
}
