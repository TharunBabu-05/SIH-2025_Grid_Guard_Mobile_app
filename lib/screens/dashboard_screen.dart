import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/phase_data_provider.dart';
import '../config/app_config.dart';
import '../widgets/connection_status.dart';
import '../widgets/phase_meter_box.dart';
import '../widgets/fault_log_panel.dart';
import '../widgets/power_analysis_section.dart';
import '../widgets/relay_control_panel.dart';
import 'phase_graphs_screen.dart';
import 'history_download_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _ipController = TextEditingController(
    text: AppConstants.defaultIp,
  );

  @override
  void initState() {
    super.initState();
    // Initialize WebSocket connection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<PhaseDataProvider>(context, listen: false);
      provider.initializeWebSocket(_ipController.text);
    });
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  void _showIpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ESP32 IP Configuration'),
        content: TextField(
          controller: _ipController,
          decoration: const InputDecoration(
            labelText: 'IP Address',
            hintText: '10.189.10.133',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final provider = Provider.of<PhaseDataProvider>(
                context,
                listen: false,
              );
              provider.updateIp(_ipController.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reconnecting...')),
              );
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.electric_bolt,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppConstants.appName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Real-time Monitoring',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
                ),
              ],
            ),
          ],
        ),
        actions: [
          const ConnectionStatusWidget(),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showIpDialog,
            tooltip: 'Configure IP',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final provider = Provider.of<PhaseDataProvider>(
                context,
                listen: false,
              );
              provider.reconnect();
            },
            tooltip: 'Reconnect',
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Consumer<PhaseDataProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Phase Cut Alerts
                if (provider.rPhase.status == 'critical')
                  _buildPhaseAlert('R Phase Cut Detected!', AppColors.rPhase),
                if (provider.yPhase.status == 'critical')
                  _buildPhaseAlert('Y Phase Cut Detected!', AppColors.yPhase),
                if (provider.bPhase.status == 'critical')
                  _buildPhaseAlert('B Phase Cut Detected!', AppColors.bPhase),

                const SizedBox(height: AppDimensions.padding),

                // Phase Meter Box - fills upper space
                PhaseMeterBox(provider: provider),

                const SizedBox(height: AppDimensions.padding),

                // Relay Control Panel
                const RelayControlPanel(),

                const SizedBox(height: AppDimensions.padding),

                // Fault Log Panel - below the phase meter
                FaultLogPanel(provider: provider),

                const SizedBox(height: AppDimensions.padding),

                // Power Analysis Section - at the bottom
                PowerAnalysisSection(provider: provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhaseAlert(String message, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        color: AppColors.cardBackground,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryBlue, AppColors.cardBackground],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.electric_bolt,
                    size: 40,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppConstants.appName,
                    style: AppTextStyles.heading.copyWith(fontSize: 20),
                  ),
                  const Text('Monitoring System'),
                ],
              ),
            ),
            _buildDrawerItem(Icons.dashboard, 'Dashboard', true),
            _buildDrawerItem(Icons.show_chart, 'Phase Graphs', false),
            _buildDrawerItem(Icons.history, 'History & Download', false),
            _buildDrawerItem(Icons.view_in_ar, 'Real-Time View 3D', false),
            const Divider(),
            _buildDrawerItem(Icons.warning, 'Recent Faults', false),
            _buildDrawerItem(Icons.bar_chart, 'Fault Statistics', false),
            const Divider(),
            _buildDrawerItem(Icons.logout, 'Logout', false),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, bool isActive) {
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppColors.primaryBlue : AppColors.textWhite,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? AppColors.primaryBlue : AppColors.textWhite,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      tileColor: isActive
          ? AppColors.primaryBlue.withOpacity(0.1)
          : Colors.transparent,
      onTap: () {
        Navigator.pop(context);
        if (title == 'Phase Graphs') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PhaseGraphsScreen(),
            ),
          );
        } else if (title == 'History & Download') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const HistoryDownloadScreen(),
            ),
          );
        } else if (title == 'Logout') {
          // Handle logout
        }
      },
    );
  }
}
