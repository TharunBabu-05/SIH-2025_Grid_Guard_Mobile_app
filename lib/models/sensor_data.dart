class SensorData {
  final DateTime timestamp;
  final double rVoltage;
  final double rCurrent;
  final double yVoltage;
  final double yCurrent;
  final double bVoltage;
  final double bCurrent;
  final bool fault;
  final String? faultType;

  SensorData({
    required this.timestamp,
    required this.rVoltage,
    required this.rCurrent,
    required this.yVoltage,
    required this.yCurrent,
    required this.bVoltage,
    required this.bCurrent,
    required this.fault,
    this.faultType,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      rVoltage: (json['R_V'] ?? 0.0).toDouble(),
      rCurrent: (json['R_I'] ?? 0.0).toDouble(),
      yVoltage: (json['Y_V'] ?? 0.0).toDouble(),
      yCurrent: (json['Y_I'] ?? 0.0).toDouble(),
      bVoltage: (json['B_V'] ?? 0.0).toDouble(),
      bCurrent: (json['B_I'] ?? 0.0).toDouble(),
      fault: json['fault'] == true || json['Fault'] == 'YES',
      faultType: json['fault_type'] ?? json['Fault_Type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'R_V': rVoltage,
      'R_I': rCurrent,
      'Y_V': yVoltage,
      'Y_I': yCurrent,
      'B_V': bVoltage,
      'B_I': bCurrent,
      'fault': fault,
      'fault_type': faultType,
    };
  }

  double get totalPower => (rVoltage * rCurrent) + (yVoltage * yCurrent) + (bVoltage * bCurrent);
}
