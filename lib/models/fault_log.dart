class FaultLog {
  final int id;
  final DateTime timestamp;
  final String phase; // 'R', 'Y', 'B'
  final String faultType; // 'PHASE_CUT', 'LOAD_DROP'
  final int poleNumber;
  final double distance;

  FaultLog({
    required this.id,
    required this.timestamp,
    required this.phase,
    required this.faultType,
    required this.poleNumber,
    required this.distance,
  });

  factory FaultLog.fromJson(Map<String, dynamic> json, int id) {
    return FaultLog(
      id: id,
      timestamp: json['timestamp'] is int
          ? DateTime.fromMillisecondsSinceEpoch(json['timestamp'])
          : DateTime.now(),
      phase: json['phase'] ?? '',
      faultType: json['fault_type'] ?? 'UNKNOWN',
      poleNumber: json['pole_number'] ?? 0,
      distance: (json['distance'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'phase': phase,
      'fault_type': faultType,
      'pole_number': poleNumber,
      'distance': distance,
    };
  }

  String get displayMessage {
    String type = faultType == 'PHASE_CUT' ? 'Phase Cut' : 'Load Drop';
    return '$phase Phase $type detected at Pole #$poleNumber (${distance.toStringAsFixed(4)}m)';
  }

  String get shortMessage {
    return '$phase Phase - Pole #$poleNumber';
  }
}
