import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/app_config.dart';

class RelayService {
  static final RelayService _instance = RelayService._internal();
  
  factory RelayService() => _instance;
  
  RelayService._internal();

  Future<bool> controlRelay(int pin, bool state) async {
    try {
      final baseUrl = 'http://${AppConstants.defaultIp}';
      final url = Uri.parse('$baseUrl/cmd?pin=$pin&state=${state ? 1 : 0}');
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        print('✅ Relay $pin set to ${state ? "ON" : "OFF"}');
        return true;
      } else {
        print('❌ Failed to control relay $pin: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Error controlling relay $pin: $e');
      return false;
    }
  }

  // Relay 1 - Phase R (Pin 25)
  static Future<bool> toggleRelayR(bool state) => _instance.controlRelay(25, state);

  // Relay 2 - Phase Y (Pin 26)
  static Future<bool> toggleRelayY(bool state) => _instance.controlRelay(26, state);

  // Relay 3 - Phase B (Pin 27)
  static Future<bool> toggleRelayB(bool state) => _instance.controlRelay(27, state);
}
