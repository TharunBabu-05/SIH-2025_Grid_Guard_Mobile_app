import 'package:hive/hive.dart';

part 'sensor_log.g.dart';

@HiveType(typeId: 0)
class SensorLog extends HiveObject {
  @HiveField(0)
  final DateTime timestamp;

  @HiveField(1)
  final double voltageR;

  @HiveField(2)
  final double currentR;

  @HiveField(3)
  final double voltageY;

  @HiveField(4)
  final double currentY;

  @HiveField(5)
  final double voltageB;

  @HiveField(6)
  final double currentB;

  @HiveField(7)
  final double powerR;

  @HiveField(8)
  final double powerY;

  @HiveField(9)
  final double powerB;

  @HiveField(10)
  final String statusR;

  @HiveField(11)
  final String statusY;

  @HiveField(12)
  final String statusB;

  SensorLog({
    required this.timestamp,
    required this.voltageR,
    required this.currentR,
    required this.voltageY,
    required this.currentY,
    required this.voltageB,
    required this.currentB,
    required this.powerR,
    required this.powerY,
    required this.powerB,
    required this.statusR,
    required this.statusY,
    required this.statusB,
  });

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'voltageR': voltageR,
      'currentR': currentR,
      'voltageY': voltageY,
      'currentY': currentY,
      'voltageB': voltageB,
      'currentB': currentB,
      'powerR': powerR,
      'powerY': powerY,
      'powerB': powerB,
      'statusR': statusR,
      'statusY': statusY,
      'statusB': statusB,
    };
  }
}
