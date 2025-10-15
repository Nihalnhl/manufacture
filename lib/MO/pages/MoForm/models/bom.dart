class Bom {
  final int id;
  final String name;

  Bom({required this.id, required this.name});

  factory Bom.fromJson(Map<String, dynamic> json) {
    return Bom(id: json['id'] ?? 0, name: json['product_tmpl_id'][1] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
