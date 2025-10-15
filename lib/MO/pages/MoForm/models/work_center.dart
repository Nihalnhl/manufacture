class WorkCenter {
  final int id;
  final String name;

  WorkCenter({required this.id, required this.name});

  factory WorkCenter.fromJson(Map<String, dynamic> json) {
    return WorkCenter(id: json['id'] ?? 0, name: json['name'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
