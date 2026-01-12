import 'package:hive_flutter/hive_flutter.dart';
import '../models/sensor_log.dart';

class StorageService {
  static const String _boxName = 'sensor_logs';
  static Box<SensorLog>? _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SensorLogAdapter());
    _box = await Hive.openBox<SensorLog>(_boxName);
  }

  static Future<void> saveLog(SensorLog log) async {
    await _box?.add(log);
    
    // Keep only last 10000 records to prevent storage overflow
    if ((_box?.length ?? 0) > 10000) {
      await _box?.deleteAt(0);
    }
  }

  static List<SensorLog> getAllLogs() {
    return _box?.values.toList() ?? [];
  }

  static List<SensorLog> getLogsInRange(DateTime start, DateTime end) {
    return _box?.values
            .where((log) =>
                log.timestamp.isAfter(start) && log.timestamp.isBefore(end))
            .toList() ??
        [];
  }

  static Future<void> clearAllLogs() async {
    await _box?.clear();
  }

  static int getLogCount() {
    return _box?.length ?? 0;
  }

  static Future<void> close() async {
    await _box?.close();
  }
}
