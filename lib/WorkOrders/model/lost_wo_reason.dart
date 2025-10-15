class LostWoReason {
  final int id;
  final String name;

  LostWoReason({required this.id, required this.name});

  factory LostWoReason.fromJson(Map<String, dynamic> json) {
    return LostWoReason(id: json['id'] ?? 0, name: json['name'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
