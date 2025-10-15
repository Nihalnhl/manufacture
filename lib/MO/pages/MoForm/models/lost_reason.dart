class LostReason {
  final int id;
  final String name;

  LostReason({required this.id, required this.name});

  factory LostReason.fromJson(Map<String, dynamic> json) {
    return LostReason(id: json['id'] ?? 0, name: json['name'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
