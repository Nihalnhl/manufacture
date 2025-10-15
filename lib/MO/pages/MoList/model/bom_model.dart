class BomLineModel {
  final int productId;
  final String productName;
  final double toConsume;

  BomLineModel({
    required this.productId,
    required this.productName,
    required this.toConsume,
  });

  factory BomLineModel.fromJson(Map<String, dynamic> json) {
    final product = json['product_id'] as List?;
    return BomLineModel(
      productId: product != null ? product[0] : 0,
      productName: product != null ? product[1] : '',
      toConsume: (json['product_qty'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'to_consume': toConsume,
    };
  }
}
