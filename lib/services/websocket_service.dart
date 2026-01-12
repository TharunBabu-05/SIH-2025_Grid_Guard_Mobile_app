import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _controller =
      StreamController<Map<String, dynamic>>.broadcast();
  Timer? _reconnectTimer;
  String _ip;
  bool _isConnected = false;
  bool _shouldReconnect = true;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;

  WebSocketService(this._ip);

  bool get isConnected => _isConnected;
  Stream<Map<String, dynamic>> get stream => _controller.stream;

  void connect() {
    if (_isConnected) return;

    try {
      print('Attempting to connect to WebSocket at ws://$_ip:81');
      _channel = IOWebSocketChannel.connect(
        Uri.parse('ws://$_ip:81'),
        connectTimeout: const Duration(seconds: 10),
      );

      _channel!.stream.listen(
        _handleMessage,
        onError: _handleError,
        onDone: _handleDisconnect,
        cancelOnError: false,
      );

      _isConnected = true;
      _reconnectAttempts = 0;
      print('WebSocket connected successfully');
    } catch (e) {
      print('Connection error: $e');
      _isConnected = false;
      _scheduleReconnect();
    }
  }

  void _handleMessage(dynamic message) {
    try {
      final data = json.decode(message.toString());
      
      // Add connection status
      data['_connected'] = true;
      
      _controller.add(data);
      
      // Log message type
      if (data['type'] == 'connection') {
        print('ESP32 connection confirmed: ${data['message']}');
      } else if (data['type'] == 'fault_log') {
        print('Fault detected: ${data['phase']} Phase at Pole ${data['pole_number']}');
      }
    } catch (e) {
      print('Parse error: $e');
    }
  }

  void _handleError(error) {
    print('WebSocket error: $error');
    _isConnected = false;
    _controller.add({'_connected': false, '_error': error.toString()});
    _scheduleReconnect();
  }

  void _handleDisconnect() {
    print('WebSocket disconnected');
    _isConnected = false;
    _controller.add({'_connected': false});
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (!_shouldReconnect || _reconnectAttempts >= _maxReconnectAttempts) {
      print('Max reconnection attempts reached or reconnection disabled');
      return;
    }

    _reconnectTimer?.cancel();
    
    // Exponential backoff: 2^attempts seconds, max 60 seconds
    int delay = (1 << _reconnectAttempts).clamp(1, 60);
    _reconnectAttempts++;
    
    print('Scheduling reconnection in $delay seconds (attempt $_reconnectAttempts)');
    
    _reconnectTimer = Timer(Duration(seconds: delay), () {
      if (_shouldReconnect && !_isConnected) {
        connect();
      }
    });
  }

  void updateIp(String newIp) {
    print('Updating IP to: $newIp');
    _ip = newIp;
    disconnect();
    connect();
  }

  void disconnect() {
    print('Disconnecting WebSocket');
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _isConnected = false;
  }

  void reconnect() {
    print('Manual reconnection requested');
    _shouldReconnect = true;
    _reconnectAttempts = 0;
    disconnect();
    connect();
  }

  void dispose() {
    print('Disposing WebSocket service');
    _shouldReconnect = false;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _controller.close();
  }
}
