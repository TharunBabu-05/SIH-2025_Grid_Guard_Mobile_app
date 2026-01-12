import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/phase_data_provider.dart';
import '../config/app_config.dart';
import '../widgets/voltage_current_chart.dart';

class PhaseGraphsScreen extends StatefulWidget {
  const PhaseGraphsScreen({super.key});

  @override
  State<PhaseGraphsScreen> createState() => _PhaseGraphsScreenState();
}

class _PhaseGraphsScreenState extends State<PhaseGraphsScreen> {
  int _selectedPhase = 0; // 0 = R, 1 = Y, 2 = B

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phase Graphs'),
      ),
      body: Consumer<PhaseDataProvider>(
        builder: (context, provider, _) {
          // Get current phase data
          final phaseData = _selectedPhase == 0
              ? provider.rPhase
              : _selectedPhase == 1
                  ? provider.yPhase
                  : provider.bPhase;
          final phaseColor = _selectedPhase == 0
              ? AppColors.rPhase
              : _selectedPhase == 1
                  ? AppColors.yPhase
                  : AppColors.bPhase;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Phase Selection Buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildPhaseButton('R Phase', 0, AppColors.rPhase),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildPhaseButton('Y Phase', 1, AppColors.yPhase),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildPhaseButton('B Phase', 2, AppColors.bPhase),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.padding),

                // Current Values Display
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.padding),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildValueDisplay(
                          'Voltage',
                          '${phaseData.voltage.toStringAsFixed(2)} V',
                          phaseColor,
                          Icons.electric_bolt,
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppColors.borderColor,
                        ),
                        _buildValueDisplay(
                          'Current',
                          '${phaseData.current.toStringAsFixed(2)} A',
                          phaseColor,
                          Icons.waves,
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: AppColors.borderColor,
                        ),
                        _buildValueDisplay(
                          'Power',
                          '${phaseData.power.toStringAsFixed(2)} W',
                          phaseColor,
                          Icons.flash_on,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.padding),

                // Voltage-Current Graph (Half page height)
                Card(
                  child: Container(
                    height: 300,
                    padding: const EdgeInsets.all(AppDimensions.padding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_getPhaseName(_selectedPhase)} - Historical Data',
                          style: AppTextStyles.subheading.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: VoltageCurrentChart(
                            provider: provider,
                            phase: _selectedPhase,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildValueDisplay(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textWhite.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPhaseButton(String label, int phaseIndex, Color color) {
    final isSelected = _selectedPhase == phaseIndex;

    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedPhase = phaseIndex;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? color : AppColors.cardBackground,
        foregroundColor: isSelected ? Colors.black : color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: color,
            width: isSelected ? 3 : 1,
          ),
        ),
        elevation: isSelected ? 8 : 2,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  String _getPhaseName(int phase) {
    switch (phase) {
      case 0:
        return 'R Phase';
      case 1:
        return 'Y Phase';
      case 2:
        return 'B Phase';
      default:
        return 'Unknown';
    }
  }
}
