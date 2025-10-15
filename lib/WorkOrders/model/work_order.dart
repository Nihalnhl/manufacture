class WorkOrder {
  final int id;
  final String operation;
  final String workCenter;
  final int workCenterId;
  final String product;
  final double quantity;
  final double expectedDuration;
  final double realDuration;
  final String status;

  WorkOrder({
    required this.id,
    required this.operation,
    required this.workCenter,
    required this.workCenterId,
    required this.product,
    required this.quantity,
    required this.expectedDuration,
    required this.realDuration,
    required this.status,
  });

  factory WorkOrder.fromJson(Map<String, dynamic> json) {
    return WorkOrder(
      id: json['id'] ?? 0,
      operation: json['name'] ?? '',
      workCenter: json['workcenter_id'][1] ?? '',
      workCenterId: json['workcenter_id'][0] ?? 0,
      product: json['product_id'][1] ?? '',
      quantity: (json['quantity'] ?? 0).toDouble(),
      expectedDuration: json['duration_expected'] ?? '',
      realDuration: json['duration'] ?? '',
      status: json['state'] ?? '',
    );
  }

  String get formattedDuration {
    if (realDuration == null || realDuration == 0.0) return '00:00';
    final totalMinutes = (realDuration! * 60).round();
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  String get formattedExpectedDuration {
    if (expectedDuration == null || expectedDuration == 0.0) return '00:00';
    final totalMinutes = (expectedDuration! * 60).round();
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }
}
