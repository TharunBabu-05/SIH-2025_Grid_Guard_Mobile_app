import 'package:flutter/material.dart';

class AppColors {
  // Background Colors
  static const Color background = Color(0xFF0a0e1a);
  static const Color cardBackground = Color(0xFF1a1d29);
  static const Color cardBackgroundLight = Color(0xFF2a2d3a);
  static const Color primaryBlue = Color(0xFF6495ff);
  static const Color textWhite = Color(0xFFffffff);

  // Phase Colors
  static const Color rPhase = Color(0xFFff6b6b); // Red
  static const Color yPhase = Color(0xFFffd93d); // Yellow
  static const Color bPhase = Color(0xFF6bcbff); // Blue

  // Status Colors
  static const Color statusNormal = Color(0xFF44ff88); // Green
  static const Color statusWarning = Color(0xFFffd93d); // Yellow
  static const Color statusCritical = Color(0xFFff4444); // Red
  static const Color statusOffline = Color(0xFF999999); // Gray

  // UI Elements
  static const Color borderColor = Color(0xFF3a3d4a);
  static const Color shadowColor = Colors.black26;

  // Gradients
  static LinearGradient cardGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardBackground, cardBackgroundLight],
  );

  static Color getPhaseColor(String phase) {
    switch (phase.toUpperCase()) {
      case 'R':
        return rPhase;
      case 'Y':
        return yPhase;
      case 'B':
        return bPhase;
      default:
        return primaryBlue;
    }
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'normal':
        return statusNormal;
      case 'warning':
        return statusWarning;
      case 'critical':
      case 'cut':
        return statusCritical;
      default:
        return statusOffline;
    }
  }
}

class AppTextStyles {
  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textWhite,
  );

  static const TextStyle subheading = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textWhite,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textWhite,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textWhite,
  );

  static const TextStyle value = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textWhite,
  );

  static const TextStyle small = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textWhite,
  );
}

class AppConstants {
  static const String appName = 'Grid Guard';
  static const String defaultIp = '192.168.4.1';
  static const int webSocketPort = 81;
  static const double energyRate = 7.50; // ₹/kWh
  static const int maxDataPoints = 12;
  static const int maxFaultLogs = 10;
  static const Duration autoLogoutDuration = Duration(minutes: 30);

  // Measurement thresholds
  static const double voltageMin = 0.0;
  static const double voltageMax = 15.0;
  static const double currentMin = 0.0;
  static const double currentMax = 1.6;
  static const double maxPower = 15000.0; // W

  // RC timing thresholds
  static const Map<String, int> rcThresholds = {
    'section1': 800,
    'section2': 2100,
    'section3': 3150,
  };

  // Pole distances
  static const Map<int, double> poleDistances = {
    2: 0.5333,
    3: 1.0666,
    4: 1.5999,
    5: 2.1332,
  };
}

class AppDimensions {
  static const double padding = 16.0;
  static const double paddingSmall = 8.0;
  static const double paddingLarge = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;
  static const double iconSize = 24.0;
  static const double iconSizeLarge = 32.0;
}
