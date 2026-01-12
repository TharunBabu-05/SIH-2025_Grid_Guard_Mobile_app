import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/phase_data_provider.dart';
import '../config/app_config.dart';

class RelayControlPanel extends StatefulWidget {
  const RelayControlPanel({super.key});

  @override
  State<RelayControlPanel> createState() => _RelayControlPanelState();
}

class _RelayControlPanelState extends State<RelayControlPanel> {
  bool _isLoadingR = false;
  bool _isLoadingY = false;
  bool _isLoadingB = false;

  Future<void> _toggleRelay(String phase) async {
    final provider = context.read<PhaseDataProvider>();
    
    setState(() {
      if (phase == 'R') _isLoadingR = true;
      if (phase == 'Y') _isLoadingY = true;
      if (phase == 'B') _isLoadingB = true;
    });

    bool success = false;
    try {
      if (phase == 'R') {
        success = await provider.toggleRelayR();
      } else if (phase == 'Y') {
        success = await provider.toggleRelayY();
      } else if (phase == 'B') {
        success = await provider.toggleRelayB();
      }

      if (mounted) {
        final provider = context.read<PhaseDataProvider>();
        bool isOn = false;
        if (phase == 'R') isOn = provider.relayStateR;
        if (phase == 'Y') isOn = provider.relayStateY;
        if (phase == 'B') isOn = provider.relayStateB;
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Phase $phase relay turned ${isOn ? "ON" : "OFF"}'
                  : 'Failed to toggle Phase $phase relay',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          if (phase == 'R') _isLoadingR = false;
          if (phase == 'Y') _isLoadingY = false;
          if (phase == 'B') _isLoadingB = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(AppDimensions.padding),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.power_settings_new, color: AppColors.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  'Relay Control',
                  style: AppTextStyles.subheading,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildRelayButton('R', AppColors.rPhase, _isLoadingR),
                _buildRelayButton('Y', AppColors.yPhase, _isLoadingY),
                _buildRelayButton('B', AppColors.bPhase, _isLoadingB),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Tap to toggle relay for each phase',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textWhite.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelayButton(String phase, Color color, bool isLoading) {
    return Consumer<PhaseDataProvider>(
      builder: (context, provider, _) {
        bool isOn = false;
        if (phase == 'R') isOn = provider.relayStateR;
        if (phase == 'Y') isOn = provider.relayStateY;
        if (phase == 'B') isOn = provider.relayStateB;
        
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _toggleRelay(phase),
              style: ElevatedButton.styleFrom(
                backgroundColor: isOn ? color : color.withOpacity(0.3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(isOn ? Icons.power : Icons.power_off, size: 24),
                        const SizedBox(height: 4),
                        Text(
                          'Phase $phase',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isOn ? 'ON' : 'OFF',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
