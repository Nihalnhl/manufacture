class ByProduct {
  final int id;
  final String product;

  ByProduct({required this.id, required this.product});

  factory ByProduct.fromJson(Map<String, dynamic> json) {
    return ByProduct(id: json['id'] ?? 0, product: json['product_id'][1] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'product': product};
  }
}
