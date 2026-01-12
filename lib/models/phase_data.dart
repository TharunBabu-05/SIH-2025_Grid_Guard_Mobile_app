class PhaseData {
  final double voltage;
  final double current;
  final double power;
  final String status; // 'normal', 'warning', 'critical'
  final double? baseline;
  final bool? relayCut;
  final int? faultPole;
  final double? faultDistance;
  final int? rcTime;

  PhaseData({
    required this.voltage,
    required this.current,
    required this.power,
    required this.status,
    this.baseline,
    this.relayCut,
    this.faultPole,
    this.faultDistance,
    this.rcTime,
  });

  factory PhaseData.fromJson(Map<String, dynamic> json, String phase) {
    return PhaseData(
      voltage: _toDouble(json['voltage_$phase']),
      current: _toDouble(json['current_$phase']),
      power: _toDouble(json['power_$phase']),
      status: _mapStatus(json['status_$phase']),
      baseline: _toDoubleOrNull(json['baseline_$phase']),
      relayCut: json['relay_$phase'] as bool?,
      faultPole: json['pole_$phase'] as int?,
      faultDistance: _toDoubleOrNull(json['distance_$phase']),
      rcTime: json['rcTime_$phase'] as int?,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static double? _toDoubleOrNull(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static String _mapStatus(dynamic status) {
    if (status == null) return 'normal';
    String statusStr = status.toString().toUpperCase();
    switch (statusStr) {
      case 'NORMAL':
        return 'normal';
      case 'WARNING':
        return 'warning';
      case 'CUT':
        return 'critical';
      default:
        return 'normal';
    }
  }

  PhaseData copyWith({
    double? voltage,
    double? current,
    double? power,
    String? status,
    double? baseline,
    bool? relayCut,
    int? faultPole,
    double? faultDistance,
    int? rcTime,
  }) {
    return PhaseData(
      voltage: voltage ?? this.voltage,
      current: current ?? this.current,
      power: power ?? this.power,
      status: status ?? this.status,
      baseline: baseline ?? this.baseline,
      relayCut: relayCut ?? this.relayCut,
      faultPole: faultPole ?? this.faultPole,
      faultDistance: faultDistance ?? this.faultDistance,
      rcTime: rcTime ?? this.rcTime,
    );
  }
}
