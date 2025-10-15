class MoWorkOrder {
  final int id;
  final String? operation;
  final List<dynamic>? workCenterId;
  final double? duration;
  final double? durationExpected;
  final double? costs_hour;
  final String? state;

  MoWorkOrder({
    required this.id,
    this.operation,
    this.workCenterId,
    this.duration,
    this.durationExpected,
    this.costs_hour,
    this.state,
  });

  factory MoWorkOrder.fromJson(Map<String, dynamic> json) {
    return MoWorkOrder(
      id: json['id'] is int ? json['id'] : 0,
      operation: json['name']?.toString(),
      workCenterId: json['workcenter_id'] as List<dynamic>?,
      duration: (json['duration'] ?? 0).toDouble(),
      durationExpected: (json['duration_expected'] ?? 0).toDouble(),
      costs_hour: (json['costs_hour'] ?? 0).toDouble(),
      state: json['state']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'operation': operation,
      'workcenter_id': workCenterId,
      'duration': duration,
      'duration_expected': durationExpected,
      'costs_hour': costs_hour,
      'state': state,
    };
  }

  String get workCenterName {
    if (workCenterId != null && workCenterId!.length > 1) {
      return workCenterId![1].toString();
    }
    return '-';
  }

  String get formattedDuration {
    if (duration == null || duration == 0.0) return '00:00';
    final totalMinutes = (duration! * 60).round();
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  String get formattedExpectedDuration {
    if (durationExpected == null || durationExpected == 0.0) return '00:00';
    final totalMinutes = (durationExpected! * 60).round();
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }
}
