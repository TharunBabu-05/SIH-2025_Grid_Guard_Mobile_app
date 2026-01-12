class FaultStatus {
  final int id;
  final String phase;
  final String faultType;
  final int poleNumber;
  final double distance;
  final DateTime timestamp;
  final bool resolved;

  FaultStatus({
    required this.id,
    required this.phase,
    required this.faultType,
    required this.poleNumber,
    required this.distance,
    required this.timestamp,
    this.resolved = false,
  });

  FaultStatus copyWith({bool? resolved}) {
    return FaultStatus(
      id: id,
      phase: phase,
      faultType: faultType,
      poleNumber: poleNumber,
      distance: distance,
      timestamp: timestamp,
      resolved: resolved ?? this.resolved,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phase': phase,
      'faultType': faultType,
      'poleNumber': poleNumber,
      'distance': distance,
      'timestamp': timestamp.toIso8601String(),
      'resolved': resolved,
    };
  }

  factory FaultStatus.fromJson(Map<String, dynamic> json) {
    return FaultStatus(
      id: json['id'],
      phase: json['phase'],
      faultType: json['faultType'],
      poleNumber: json['poleNumber'],
      distance: json['distance'],
      timestamp: DateTime.parse(json['timestamp']),
      resolved: json['resolved'] ?? false,
    );
  }
}
