import 'package:flutter/material.dart';
import '../providers/phase_data_provider.dart';
import '../config/app_config.dart';

class PowerAnalysisSection extends StatelessWidget {
  final PhaseDataProvider provider;

  const PowerAnalysisSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final totalPower = provider.totalPower;
    final totalEnergy = provider.totalEnergy;
    final estimatedCost = (totalEnergy / 1000) * AppConstants.energyRate;
    final loadFactor = provider.loadFactor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Power Analysis',
          style: AppTextStyles.heading,
        ),
        const SizedBox(height: AppDimensions.padding),

        // Power Metrics Grid
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                icon: Icons.flash_on,
                title: 'Real-time Power',
                value: '${totalPower.toStringAsFixed(2)} W',
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(width: AppDimensions.padding),
            Expanded(
              child: _buildMetricCard(
                icon: Icons.battery_charging_full,
                title: 'Total Energy',
                value: '${totalEnergy.toStringAsFixed(2)} Wh',
                color: AppColors.statusNormal,
              ),
            ),
            const SizedBox(width: AppDimensions.padding),
            Expanded(
              child: _buildMetricCard(
                icon: Icons.currency_rupee,
                title: 'Estimated Cost',
                value: '₹${estimatedCost.toStringAsFixed(2)}',
                color: AppColors.yPhase,
              ),
            ),
            const SizedBox(width: AppDimensions.padding),
            Expanded(
              child: _buildMetricCard(
                icon: Icons.show_chart,
                title: 'Load Factor',
                value: '${loadFactor.toStringAsFixed(1)}%',
                color: AppColors.bPhase,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.padding),

        // Detailed Metrics and System Status
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildDetailedMetrics(totalPower),
            ),
            const SizedBox(width: AppDimensions.padding),
            Expanded(
              child: _buildSystemStatus(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.padding),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTextStyles.label.copyWith(fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTextStyles.value.copyWith(
                color: color,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedMetrics(double totalPower) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detailed Metrics',
              style: AppTextStyles.subheading,
            ),
            const SizedBox(height: AppDimensions.padding),
            _buildMetricRow('Power Factor', '1.000'),
            _buildMetricRow('Apparent Power', '${totalPower.toStringAsFixed(2)} VA'),
            _buildMetricRow('Active Power', '${totalPower.toStringAsFixed(2)} W'),
            _buildMetricRow('Energy Rate', '₹${AppConstants.energyRate}/kWh'),
            _buildMetricRow('R Phase Power', '${provider.rPhase.power.toStringAsFixed(2)} W'),
            _buildMetricRow('Y Phase Power', '${provider.yPhase.power.toStringAsFixed(2)} W'),
            _buildMetricRow('B Phase Power', '${provider.bPhase.power.toStringAsFixed(2)} W'),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemStatus() {
    final connectionStatus = provider.isConnected ? 'Live' : 'Offline';
    final connectionColor = provider.isConnected
        ? AppColors.statusNormal
        : AppColors.statusCritical;
    final uptime = provider.lastUpdate != null
        ? DateTime.now().difference(DateTime.now()).inMinutes
        : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'System Status Monitor',
              style: AppTextStyles.subheading,
            ),
            const SizedBox(height: AppDimensions.padding),
            _buildStatusRow(
              'Connection',
              connectionStatus,
              connectionColor,
            ),
            _buildMetricRow('Uptime', '$uptime minutes'),
            _buildMetricRow(
              'Data Points',
              '${provider.dataPointCount}/${AppConstants.maxDataPoints}',
            ),
            _buildMetricRow(
              'Total Load',
              '${provider.totalPower.toStringAsFixed(0)} W',
            ),
            _buildMetricRow(
              'Active Faults',
              '${provider.totalFaultCount - provider.resolvedFaultCount}',
            ),
            _buildMetricRow(
              'Resolved Faults',
              '${provider.resolvedFaultCount}',
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  provider.resetEnergy();
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reset Energy'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textWhite.withOpacity(0.7),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textWhite.withOpacity(0.7),
            ),
          ),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
