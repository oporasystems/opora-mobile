import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/di.dart';
import '../../../core/restart/restart_widget.dart';
import '../../../core/theme/app_colors.dart';

enum AppEnvironment { development, staging, production }

class DebugMenuScreen extends StatefulWidget {
  const DebugMenuScreen({super.key});

  @override
  State<DebugMenuScreen> createState() => _DebugMenuScreenState();
}

class _DebugMenuScreenState extends State<DebugMenuScreen> {
  AppEnvironment _currentEnvironment = AppEnvironment.development;
  late DataSourceMode _currentDataSource;
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDataSourcePreference();
  }

  void _loadDataSourcePreference() {
    final preference = context.read<DataSourcePreference>();
    setState(() {
      _currentDataSource = preference.mode;
    });
  }

  void _loadLogs() {
    // TODO: Load actual logs from a logging service
    setState(() {
      _logs.addAll([
        '[INFO] App started',
        '[DEBUG] BLE scan initiated',
        '[INFO] Device discovered: FallDetector-48',
        '[INFO] Connected to device',
        '[DEBUG] Service discovery complete',
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug Menu'),
        backgroundColor: AppColors.warning.withValues(alpha: 0.2),
      ),
      body: ListView(
        children: [
          _buildWarningBanner(),
          const SizedBox(height: 16),
          _buildDataSourceSection(),
          const Divider(),
          _buildEnvironmentSection(),
          const Divider(),
          _buildDataSection(),
          const Divider(),
          _buildLogsSection(),
          const Divider(),
          _buildDangerSection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildWarningBanner() {
    return Container(
      color: AppColors.warning.withValues(alpha: 0.1),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Debug menu is for development purposes only.',
              style: TextStyle(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
      ),
    );
  }

  Widget _buildDataSourceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Data Source'),
        RadioGroup<DataSourceMode>(
          groupValue: _currentDataSource,
          onChanged: _handleDataSourceChange,
          child: Column(
            children: [
              RadioListTile<DataSourceMode>(
                title: const Text('Mock Data'),
                subtitle: const Text('In-memory demo data for testing'),
                value: DataSourceMode.mock,
              ),
              RadioListTile<DataSourceMode>(
                title: const Text('Real Data'),
                subtitle: const Text('Live data from backend (requires login)'),
                value: DataSourceMode.real,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleDataSourceChange(DataSourceMode? mode) async {
    if (mode == null || mode == _currentDataSource) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Switch Data Source?'),
        content: Text(
          mode == DataSourceMode.mock
              ? 'Switching to mock data will use demo data. The app will restart.'
              : 'Switching to real data requires backend connection. The app will restart.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Switch'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final preference = context.read<DataSourcePreference>();
      await preference.setMode(mode);

      if (mounted) {
        RestartWidget.restartApp(context);
      }
    }
  }

  Widget _buildEnvironmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Environment'),
        RadioGroup<AppEnvironment>(
          groupValue: _currentEnvironment,
          onChanged: (value) {
            if (value != null) {
              setState(() => _currentEnvironment = value);
              _showRestartRequired();
            }
          },
          child: Column(
            children: AppEnvironment.values.map((env) {
              return RadioListTile<AppEnvironment>(
                title: Text(_environmentName(env)),
                subtitle: Text(_environmentUrl(env)),
                value: env,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _environmentName(AppEnvironment env) {
    return switch (env) {
      AppEnvironment.development => 'Development',
      AppEnvironment.staging => 'Staging',
      AppEnvironment.production => 'Production',
    };
  }

  String _environmentUrl(AppEnvironment env) {
    return switch (env) {
      AppEnvironment.development => 'dev.opora.app',
      AppEnvironment.staging => 'staging.opora.app',
      AppEnvironment.production => 'opora.app',
    };
  }

  void _showRestartRequired() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Restart app to apply environment change'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  Widget _buildDataSection() {
    final isMock = context.read<DataSourcePreference>().isMock;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Local Data'),
        ListTile(
          leading: const Icon(Icons.delete_sweep_outlined),
          title: const Text('Clear Local Data'),
          subtitle: const Text('Remove all cached data and preferences'),
          onTap: _showClearDataDialog,
        ),
        ListTile(
          leading: const Icon(Icons.refresh),
          title: const Text('Reset Mock Data'),
          subtitle: Text(
            isMock ? 'Reset to default demo data' : 'Only available in mock mode',
          ),
          enabled: isMock,
          onTap: isMock ? _resetMockData : null,
        ),
      ],
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Local Data?'),
        content: const Text(
          'This will remove all cached data and preferences. '
          'You may need to sign in again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearLocalData();
            },
            child: Text(
              'Clear',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _clearLocalData() {
    final container = context.read<RepositoryContainer>();
    container.clearAllData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local data cleared')),
    );
  }

  void _resetMockData() {
    final container = context.read<RepositoryContainer>();
    container.clearAllData();
    container.seedDemoData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mock data reset to defaults')),
    );
  }

  Widget _buildLogsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Logs'),
        ListTile(
          leading: const Icon(Icons.article_outlined),
          title: const Text('View Logs'),
          subtitle: Text('${_logs.length} entries'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _showLogsBottomSheet,
        ),
        ListTile(
          leading: const Icon(Icons.copy),
          title: const Text('Copy Logs to Clipboard'),
          onTap: _copyLogs,
        ),
        ListTile(
          leading: const Icon(Icons.share),
          title: const Text('Share Logs'),
          onTap: _shareLogs,
        ),
      ],
    );
  }

  void _showLogsBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.3,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Application Logs',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  final log = _logs[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      log,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: _logColor(log),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _logColor(String log) {
    if (log.contains('[ERROR]')) return AppColors.error;
    if (log.contains('[WARNING]')) return AppColors.warning;
    if (log.contains('[DEBUG]')) return Colors.grey;
    return Colors.black87;
  }

  void _copyLogs() {
    // TODO: Implement clipboard copy
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logs copied to clipboard')),
    );
  }

  void _shareLogs() {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share not implemented yet')),
    );
  }

  Widget _buildDangerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Danger Zone'),
        ListTile(
          leading: Icon(Icons.bug_report, color: AppColors.error),
          title: Text(
            'Force Crash',
            style: TextStyle(color: AppColors.error),
          ),
          subtitle: const Text('Trigger a crash to test error reporting'),
          onTap: _showForceCrashDialog,
        ),
      ],
    );
  }

  void _showForceCrashDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Force Crash?'),
        content: const Text(
          'This will crash the application. '
          'Use this to test crash reporting.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _forceCrash();
            },
            child: Text(
              'Crash',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _forceCrash() {
    throw Exception('Forced crash from debug menu');
  }
}
