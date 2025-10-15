class ScrapItem {
  final String id;
  final String name;
  final String product;
  final String MO;
  final bool origin;
  final String company;
  final String date;
  final int quantity;
  final String status;
  final bool replenish;

  ScrapItem({
    required this.id,
    required this.name,
    required this.product,
    required this.MO,
    required this.origin,
    required this.company,
    required this.date,
    required this.quantity,
    required this.status,
    required this.replenish,
  });

  factory ScrapItem.fromJson(Map<String, dynamic> json) {
    String productName = '';
    if (json['product_id'] != null &&
        json['product_id'] is List &&
        json['product_id'].length > 1) {
      final val = json['product_id'][1];
      if (val is String) {
        productName = val;
      } else if (val is List && val.isNotEmpty) {
        productName = val[0].toString(); // handles [FURN_8855] Drawer
      }
    }

    String dateDone = '';
    if (json['date_done'] != null && json['date_done'] is String) {
      dateDone = json['date_done'];
    }

    bool parseBool(dynamic value) {
      if (value is bool) return value;
      if (value is String) return value.toLowerCase() == 'true';
      return false;
    }

    return ScrapItem(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      product: productName,
      MO: (json['production_id'] != null &&
          json['production_id'] is List &&
          json['production_id'].length > 1)
          ? json['production_id'][1].toString()
          : '',
      company: (json['company_id'] != null &&
          json['company_id'] is List &&
          json['company_id'].length > 1)
          ? json['company_id'][1].toString()
          : '',
      origin: parseBool(json['origin']),
      date: dateDone,
      quantity: (json['scrap_qty'] ?? 0).toInt(),
      status: json['state'] ?? 'Unknown',
      replenish: parseBool(json['should_replenish']),
    );
  }


}
