import 'package:flutter/material.dart';
import '../providers/phase_data_provider.dart';
import '../config/app_config.dart';
import '../models/phase_data.dart';
import 'circular_gauge.dart';
import 'voltage_current_chart.dart';

class PhaseMeterBox extends StatefulWidget {
  final PhaseDataProvider provider;

  const PhaseMeterBox({super.key, required this.provider});

  @override
  State<PhaseMeterBox> createState() => _PhaseMeterBoxState();
}

class _PhaseMeterBoxState extends State<PhaseMeterBox>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTab = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    PhaseData currentPhase;
    String phaseName;
    Color phaseColor;

    switch (_selectedTab) {
      case 0:
        currentPhase = widget.provider.rPhase;
        phaseName = 'R Phase';
        phaseColor = AppColors.rPhase;
        break;
      case 1:
        currentPhase = widget.provider.yPhase;
        phaseName = 'Y Phase';
        phaseColor = AppColors.yPhase;
        break;
      case 2:
        currentPhase = widget.provider.bPhase;
        phaseName = 'B Phase';
        phaseColor = AppColors.bPhase;
        break;
      default:
        currentPhase = widget.provider.rPhase;
        phaseName = 'R Phase';
        phaseColor = AppColors.rPhase;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Phase Tabs
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'R Phase'),
                Tab(text: 'Y Phase'),
                Tab(text: 'B Phase'),
              ],
              indicatorColor: phaseColor,
              labelColor: phaseColor,
              unselectedLabelColor: AppColors.textWhite.withOpacity(0.6),
            ),
            const SizedBox(height: AppDimensions.padding),

            // Phase Status
            _buildPhaseStatus(phaseName, currentPhase, phaseColor),
            const SizedBox(height: AppDimensions.padding),

            // Circular Gauges
            Row(
              children: [
                Expanded(
                  child: CircularGauge(
                    title: 'Voltage',
                    value: currentPhase.voltage,
                    maxValue: AppConstants.voltageMax,
                    unit: 'V',
                    color: phaseColor,
                  ),
                ),
                const SizedBox(width: AppDimensions.padding),
                Expanded(
                  child: CircularGauge(
                    title: 'Current',
                    value: currentPhase.current,
                    maxValue: AppConstants.currentMax,
                    unit: 'A',
                    color: phaseColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhaseStatus(
      String phaseName, PhaseData phase, Color phaseColor) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.padding),
      decoration: BoxDecoration(
        color: phaseColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
        border: Border.all(color: phaseColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                phaseName,
                style: AppTextStyles.subheading.copyWith(color: phaseColor),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.getStatusColor(phase.status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  phase.status.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildInfoItem('Power', '${phase.power.toStringAsFixed(2)} W'),
              const SizedBox(width: 16),
              if (phase.baseline != null)
                _buildInfoItem(
                    'Baseline', '${phase.baseline!.toStringAsFixed(3)} A'),
            ],
          ),
          if (phase.relayCut == true) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.warning, color: AppColors.statusCritical, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Relay Cut - Pole #${phase.faultPole} (${phase.faultDistance?.toStringAsFixed(4)}m)',
                  style: const TextStyle(
                    color: AppColors.statusCritical,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
          if (widget.provider.lastUpdate != null) ...[
            const SizedBox(height: 8),
            Text(
              'Last Update: ${_formatTime(widget.provider.lastUpdate!)}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textWhite.withOpacity(0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textWhite.withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:'
        '${time.second.toString().padLeft(2, '0')}';
  }
}
