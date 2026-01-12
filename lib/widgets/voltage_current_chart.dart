import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/phase_data_provider.dart';
import '../config/app_config.dart';

class VoltageCurrentChart extends StatelessWidget {
  final PhaseDataProvider provider;
  final int phase; // 0 = R, 1 = Y, 2 = B

  const VoltageCurrentChart({
    super.key,
    required this.provider,
    required this.phase,
  });

  @override
  Widget build(BuildContext context) {
    final data = provider.historicalData;
    
    if (data.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: const Text('Waiting for data...'),
      );
    }

    return Container(
      height: 250,
      padding: const EdgeInsets.all(AppDimensions.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Voltage vs Current (Last 12 Points)',
            style: AppTextStyles.label,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LineChart(
              _buildChartData(data),
              duration: const Duration(milliseconds: 250),
            ),
          ),
        ],
      ),
    );
  }

  LineChartData _buildChartData(List<Map<String, dynamic>> data) {
    List<FlSpot> voltageSpots = [];
    List<FlSpot> currentSpots = [];

    String voltageKey = phase == 0
        ? 'rVoltage'
        : phase == 1
            ? 'yVoltage'
            : 'bVoltage';
    String currentKey = phase == 0
        ? 'rCurrent'
        : phase == 1
            ? 'yCurrent'
            : 'bCurrent';

    for (int i = 0; i < data.length; i++) {
      voltageSpots.add(FlSpot(
        i.toDouble(),
        (data[i][voltageKey] as double?) ?? 0.0,
      ));
      currentSpots.add(FlSpot(
        i.toDouble(),
        (data[i][currentKey] as double?) ?? 0.0,
      ));
    }

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: 2,
        verticalInterval: 2,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: AppColors.borderColor.withOpacity(0.3),
            strokeWidth: 1,
          );
        },
        getDrawingVerticalLine: (value) {
          return FlLine(
            color: AppColors.borderColor.withOpacity(0.3),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 3,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 10,
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 5,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toStringAsFixed(0),
                style: const TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 10,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(
          color: AppColors.borderColor,
          width: 1,
        ),
      ),
      minX: 0,
      maxX: (data.length - 1).toDouble(),
      minY: 0,
      maxY: 15,
      lineBarsData: [
        // Voltage line
        LineChartBarData(
          spots: voltageSpots,
          isCurved: true,
          color: AppColors.primaryBlue,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 3,
                color: AppColors.primaryBlue,
                strokeWidth: 2,
                strokeColor: AppColors.background,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                AppColors.primaryBlue.withOpacity(0.3),
                AppColors.primaryBlue.withOpacity(0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        // Current line (scaled to match voltage range for visibility)
        LineChartBarData(
          spots: currentSpots
              .map((spot) => FlSpot(spot.x, spot.y * 10))
              .toList(),
          isCurved: true,
          color: AppColors.bPhase,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 3,
                color: AppColors.bPhase,
                strokeWidth: 2,
                strokeColor: AppColors.background,
              );
            },
          ),
        ),
      ],
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              String label = spot.barIndex == 0 ? 'V' : 'A';
              double value = spot.barIndex == 0 ? spot.y : spot.y / 10;
              return LineTooltipItem(
                '${value.toStringAsFixed(2)} $label',
                TextStyle(
                  color: spot.bar.color,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }
}
