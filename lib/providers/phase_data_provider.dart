import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/phase_data.dart';
import '../models/fault_log.dart';
import '../models/fault_status.dart';
import '../models/sensor_log.dart';
import '../services/websocket_service.dart';
import '../services/storage_service.dart';
import '../services/relay_service.dart';

class PhaseDataProvider with ChangeNotifier {
  WebSocketService? _webSocketService;
  StreamSubscription? _subscription;

  PhaseData _rPhase = PhaseData(voltage: 0, current: 0, power: 0, status: 'normal');
  PhaseData _yPhase = PhaseData(voltage: 0, current: 0, power: 0, status: 'normal');
  PhaseData _bPhase = PhaseData(voltage: 0, current: 0, power: 0, status: 'normal');

  final List<FaultLog> _faultLogs = [];
  final List<FaultStatus> _faultStatuses = [];
  final List<Map<String, dynamic>> _historicalData = [];
  
  bool _isConnected = false;
  DateTime? _lastUpdate;
  int _dataPointCount = 0;
  int _faultIdCounter = 0;
  double _totalEnergy = 0.0; // in Wh
  DateTime? _energyStartTime;
  
  // Relay states
  bool _relayStateR = false;
  bool _relayStateY = false;
  bool _relayStateB = false;

  // Getters
  PhaseData get rPhase => _rPhase;
  PhaseData get yPhase => _yPhase;
  PhaseData get bPhase => _bPhase;
  List<FaultLog> get faultLogs => List.unmodifiable(_faultLogs);
  List<FaultStatus> get faultStatuses => List.unmodifiable(_faultStatuses);
  List<Map<String, dynamic>> get historicalData => List.unmodifiable(_historicalData);
  bool get isConnected => _isConnected;
  DateTime? get lastUpdate => _lastUpdate;
  int get dataPointCount => _dataPointCount;
  double get totalEnergy => _totalEnergy;
  double get totalPower => _rPhase.power + _yPhase.power + _bPhase.power;
  double get loadFactor => (totalPower / 15000) * 100;
  
  int get resolvedFaultCount => _faultStatuses.where((f) => f.resolved).length;
  int get totalFaultCount => _faultStatuses.length;
  
  bool get relayStateR => _relayStateR;
  bool get relayStateY => _relayStateY;
  bool get relayStateB => _relayStateB;

  void initializeWebSocket(String ip) {
    _webSocketService?.dispose();
    _webSocketService = WebSocketService(ip);
    _energyStartTime = DateTime.now();

    _subscription = _webSocketService!.stream.listen((data) {
      _handleWebSocketMessage(data);
    });

    _webSocketService!.connect();
  }

  void _handleWebSocketMessage(Map<String, dynamic> data) {
    // Check connection status
    _isConnected = data['_connected'] ?? false;

    if (data['type'] == 'fault_log') {
      _handleFaultLog(data);
    } else if (data['voltage_R'] != null) {
      _handleSensorData(data);
    }

    notifyListeners();
  }

  void _handleSensorData(Map<String, dynamic> data) {
    // Update phase data
    _rPhase = PhaseData.fromJson(data, 'R');
    _yPhase = PhaseData.fromJson(data, 'Y');
    _bPhase = PhaseData.fromJson(data, 'B');

    // Apply logic: if current is 0, voltage should also be 0
    if (_rPhase.current == 0) {
      _rPhase = _rPhase.copyWith(voltage: 0, power: 0);
    }
    if (_yPhase.current == 0) {
      _yPhase = _yPhase.copyWith(voltage: 0, power: 0);
    }
    if (_bPhase.current == 0) {
      _bPhase = _bPhase.copyWith(voltage: 0, power: 0);
    }

    _lastUpdate = DateTime.now();
    
    // Save to local storage
    _saveDataToStorage();
    
    // Update energy calculation
    if (_energyStartTime != null) {
      double timeDiffHours = DateTime.now().difference(_energyStartTime!).inSeconds / 3600.0;
      _totalEnergy += totalPower * timeDiffHours;
      _energyStartTime = DateTime.now();
    }

    // Add to historical data (keep last 12 points)
    _historicalData.add({
      'timestamp': _lastUpdate,
      'rVoltage': _rPhase.voltage,
      'rCurrent': _rPhase.current,
      'yVoltage': _yPhase.voltage,
      'yCurrent': _yPhase.current,
      'bVoltage': _bPhase.voltage,
      'bCurrent': _bPhase.current,
    });

    if (_historicalData.length > 12) {
      _historicalData.removeAt(0);
    }

    _dataPointCount = _historicalData.length;
  }

  void _saveDataToStorage() {
    final log = SensorLog(
      timestamp: DateTime.now(),
      voltageR: _rPhase.voltage,
      currentR: _rPhase.current,
      powerR: _rPhase.power,
      statusR: _rPhase.status,
      voltageY: _yPhase.voltage,
      currentY: _yPhase.current,
      powerY: _yPhase.power,
      statusY: _yPhase.status,
      voltageB: _bPhase.voltage,
      currentB: _bPhase.current,
      powerB: _bPhase.power,
      statusB: _bPhase.status,
    );
    
    StorageService.saveLog(log);
  }

  // Relay control methods
  Future<bool> toggleRelayR() async {
    _relayStateR = !_relayStateR;
    final success = await RelayService.toggleRelayR(_relayStateR);
    if (!success) {
      _relayStateR = !_relayStateR; // Revert on failure
    }
    notifyListeners();
    return success;
  }

  Future<bool> toggleRelayY() async {
    _relayStateY = !_relayStateY;
    final success = await RelayService.toggleRelayY(_relayStateY);
    if (!success) {
      _relayStateY = !_relayStateY; // Revert on failure
    }
    notifyListeners();
    return success;
  }

  Future<bool> toggleRelayB() async {
    _relayStateB = !_relayStateB;
    final success = await RelayService.toggleRelayB(_relayStateB);
    if (!success) {
      _relayStateB = !_relayStateB; // Revert on failure
    }
    notifyListeners();
    return success;
  }

  void _handleFaultLog(Map<String, dynamic> data) {
    final faultLog = FaultLog.fromJson(data, ++_faultIdCounter);
    
    // Add to fault logs (keep last 10)
    _faultLogs.insert(0, faultLog);
    if (_faultLogs.length > 10) {
      _faultLogs.removeLast();
    }

    // Check if this fault already exists in statuses
    bool exists = _faultStatuses.any((f) =>
        f.phase == faultLog.phase &&
        f.poleNumber == faultLog.poleNumber &&
        !f.resolved);

    if (!exists) {
      _faultStatuses.insert(0, FaultStatus(
        id: faultLog.id,
        phase: faultLog.phase,
        faultType: faultLog.faultType,
        poleNumber: faultLog.poleNumber,
        distance: faultLog.distance,
        timestamp: faultLog.timestamp,
      ));
    }
  }

  void toggleFaultResolved(int faultId) {
    final index = _faultStatuses.indexWhere((f) => f.id == faultId);
    if (index != -1) {
      _faultStatuses[index] = _faultStatuses[index].copyWith(
        resolved: !_faultStatuses[index].resolved,
      );
      notifyListeners();
    }
  }

  void clearResolvedFaults() {
    _faultStatuses.removeWhere((f) => f.resolved);
    notifyListeners();
  }

  void reconnect() {
    _webSocketService?.reconnect();
  }

  void updateIp(String newIp) {
    _webSocketService?.updateIp(newIp);
  }

  void resetEnergy() {
    _totalEnergy = 0.0;
    _energyStartTime = DateTime.now();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _webSocketService?.dispose();
    super.dispose();
  }
}
