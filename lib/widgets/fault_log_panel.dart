import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../providers/phase_data_provider.dart';
import '../config/app_config.dart';

class FaultLogPanel extends StatelessWidget {
  final PhaseDataProvider provider;

  const FaultLogPanel({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Fault Monitoring',
              style: AppTextStyles.subheading,
            ),
            const SizedBox(height: AppDimensions.padding),

            // Fault Logs Section
            _buildFaultLogsSection(),

            const Divider(height: 32),

            // Fault Status Section
            _buildFaultStatusSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildFaultLogsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.history, size: 20),
            const SizedBox(width: 8),
            Text(
              'Recent Faults (${provider.faultLogs.length}/10)',
              style: AppTextStyles.label,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundLight.withOpacity(0.5),
            borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: provider.faultLogs.isEmpty
              ? const Center(
                  child: Text(
                    'No faults detected',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: provider.faultLogs.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final fault = provider.faultLogs[index];
                    final phaseColor = AppColors.getPhaseColor(fault.phase);

                    return Container(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: phaseColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              fault.phase,
                              style: TextStyle(
                                color: phaseColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  fault.faultType == 'PHASE_CUT'
                                      ? 'Phase Cut'
                                      : 'Load Drop',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'Pole #${fault.poleNumber} (${fault.distance.toStringAsFixed(4)}m)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textWhite.withOpacity(0.7),
                                  ),
                                ),
                                Text(
                                  _formatTime(fault.timestamp),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textWhite.withOpacity(0.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFaultStatusSection() {
    final resolvedCount = provider.resolvedFaultCount;
    final totalCount = provider.totalFaultCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.checklist, size: 20),
            const SizedBox(width: 8),
            Text(
              'Fault Status ($resolvedCount/$totalCount Resolved)',
              style: AppTextStyles.label,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.cardBackgroundLight.withOpacity(0.5),
            borderRadius: BorderRadius.circular(AppDimensions.borderRadius),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: provider.faultStatuses.isEmpty
              ? const Center(
                  child: Text(
                    'No active faults',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: provider.faultStatuses.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final status = provider.faultStatuses[index];
                    final phaseColor = AppColors.getPhaseColor(status.phase);

                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: status.resolved
                            ? AppColors.statusNormal.withOpacity(0.1)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Checkbox(
                            value: status.resolved,
                            onChanged: (_) {
                              provider.toggleFaultResolved(status.id);
                            },
                            activeColor: AppColors.statusNormal,
                          ),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: phaseColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              status.phase,
                              style: TextStyle(
                                color: phaseColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pole #${status.poleNumber} - ${status.faultType}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    decoration: status.resolved
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                Text(
                                  '${status.distance.toStringAsFixed(4)}m',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textWhite.withOpacity(0.7),
                                    decoration: status.resolved
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (status.resolved)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.statusNormal,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Resolved',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return DateFormat('HH:mm:ss').format(time);
  }
}
