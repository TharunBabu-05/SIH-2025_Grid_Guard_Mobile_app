import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../services/storage_service.dart';
import '../models/sensor_log.dart';
import '../config/app_config.dart';

class HistoryDownloadScreen extends StatefulWidget {
  const HistoryDownloadScreen({super.key});

  @override
  State<HistoryDownloadScreen> createState() => _HistoryDownloadScreenState();
}

class _HistoryDownloadScreenState extends State<HistoryDownloadScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  List<SensorLog> _filteredLogs = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAllLogs();
  }

  void _loadAllLogs() {
    setState(() {
      _filteredLogs = StorageService.getAllLogs();
    });
  }

  void _filterLogs() {
    if (_startDate == null || _endDate == null) {
      _loadAllLogs();
      return;
    }

    setState(() {
      _filteredLogs = StorageService.getLogsInRange(_startDate!, _endDate!);
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _filterLogs();
    }
  }

  Future<void> _exportToExcel() async {
    if (_filteredLogs.isEmpty) {
      _showSnackBar('No data to export');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Request storage permission
      if (Platform.isAndroid) {
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          status = await Permission.storage.request();
          if (!status.isGranted) {
            _showSnackBar('Storage permission denied');
            setState(() => _isLoading = false);
            return;
          }
        }
      }

      // Create Excel file
      var excel = Excel.createExcel();
      Sheet sheetObject = excel['Sensor Data'];

      // Add headers
      sheetObject.appendRow([
        TextCellValue('Timestamp'),
        TextCellValue('Voltage R (V)'),
        TextCellValue('Current R (A)'),
        TextCellValue('Power R (W)'),
        TextCellValue('Status R'),
        TextCellValue('Voltage Y (V)'),
        TextCellValue('Current Y (A)'),
        TextCellValue('Power Y (W)'),
        TextCellValue('Status Y'),
        TextCellValue('Voltage B (V)'),
        TextCellValue('Current B (A)'),
        TextCellValue('Power B (W)'),
        TextCellValue('Status B'),
      ]);

      // Add data rows
      for (var log in _filteredLogs) {
        sheetObject.appendRow([
          TextCellValue(DateFormat('yyyy-MM-dd HH:mm:ss').format(log.timestamp)),
          DoubleCellValue(log.voltageR),
          DoubleCellValue(log.currentR),
          DoubleCellValue(log.powerR),
          TextCellValue(log.statusR),
          DoubleCellValue(log.voltageY),
          DoubleCellValue(log.currentY),
          DoubleCellValue(log.powerY),
          TextCellValue(log.statusY),
          DoubleCellValue(log.voltageB),
          DoubleCellValue(log.currentB),
          DoubleCellValue(log.powerB),
          TextCellValue(log.statusB),
        ]);
      }

      // Save file
      final directory = await getExternalStorageDirectory();
      final fileName = 'sensor_data_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
      final filePath = '${directory?.path}/$fileName';

      final fileBytes = excel.save();
      if (fileBytes != null) {
        File(filePath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(fileBytes);

        _showSnackBar('Exported to: $filePath');
      }
    } catch (e) {
      _showSnackBar('Export failed: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _clearAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data?'),
        content: const Text('This action cannot be undone. All stored sensor data will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusCritical,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await StorageService.clearAllLogs();
      _loadAllLogs();
      _showSnackBar('All data cleared');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History & Download'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _isLoading ? null : _exportToExcel,
            tooltip: 'Export to Excel',
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _clearAllData,
            tooltip: 'Clear All Data',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Section
          Card(
            margin: const EdgeInsets.all(AppDimensions.padding),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Filter Data',
                    style: AppTextStyles.subheading.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _startDate == null
                              ? 'No date range selected'
                              : '${DateFormat('MMM dd').format(_startDate!)} - ${DateFormat('MMM dd').format(_endDate!)}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _selectDateRange,
                        icon: const Icon(Icons.date_range, size: 18),
                        label: const Text('Select Range'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  if (_startDate != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                        });
                        _loadAllLogs();
                      },
                      icon: const Icon(Icons.clear, size: 18),
                      label: const Text('Clear Filter'),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Stats Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.padding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Total Records', StorageService.getLogCount().toString()),
                _buildStatCard('Filtered', _filteredLogs.length.toString()),
              ],
            ),
          ),

          const SizedBox(height: AppDimensions.padding),

          // Data Table
          Expanded(
            child: _filteredLogs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history,
                          size: 64,
                          color: AppColors.textWhite.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No data available',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textWhite.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  )
                : Card(
                    margin: const EdgeInsets.symmetric(horizontal: AppDimensions.padding),
                    child: ListView.separated(
                      itemCount: _filteredLogs.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final log = _filteredLogs[_filteredLogs.length - 1 - index];
                        return ListTile(
                          title: Text(
                            DateFormat('MMM dd, yyyy - HH:mm:ss').format(log.timestamp),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                'R: ${log.voltageR.toStringAsFixed(2)}V / ${log.currentR.toStringAsFixed(3)}A / ${log.powerR.toStringAsFixed(2)}W',
                                style: TextStyle(fontSize: 12, color: AppColors.rPhase),
                              ),
                              Text(
                                'Y: ${log.voltageY.toStringAsFixed(2)}V / ${log.currentY.toStringAsFixed(3)}A / ${log.powerY.toStringAsFixed(2)}W',
                                style: TextStyle(fontSize: 12, color: AppColors.yPhase),
                              ),
                              Text(
                                'B: ${log.voltageB.toStringAsFixed(2)}V / ${log.currentB.toStringAsFixed(3)}A / ${log.powerB.toStringAsFixed(2)}W',
                                style: TextStyle(fontSize: 12, color: AppColors.bPhase),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textWhite.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
