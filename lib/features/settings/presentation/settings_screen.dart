import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../debug/presentation/debug_menu_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _analyticsEnabled = true;
  bool _connectionLostAlerts = true;
  int _versionTapCount = 0;
  DateTime? _lastTapTime;

  User? _currentUser;
  Device? _device;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authRepo = context.read<AuthRepository>();
    final deviceRepo = context.read<DeviceRepository>();

    final user = await authRepo.getCurrentUser();
    setState(() => _currentUser = user);

    if (user != null && user.role == UserRole.wearer) {
      final device = await deviceRepo.getDeviceForWearer(user.id);
      setState(() {
        _device = device;
        _isLoading = false;
      });

      deviceRepo.watchDeviceForWearer(user.id).listen((device) {
        if (mounted) {
          setState(() => _device = device);
        }
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabSettings),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                // Device section
                _buildSectionHeader(context, l10n.settingsDevice),
                _buildDeviceTile(context, l10n),
                const Divider(),

                // Notifications section
                _buildSectionHeader(context, l10n.settingsNotifications),
                SwitchListTile(
                  title: Text(l10n.settingsConnectionLostAlert),
                  value: _connectionLostAlerts,
                  onChanged: (value) {
                    setState(() => _connectionLostAlerts = value);
                  },
                ),
                const Divider(),

                // Analytics section
                _buildSectionHeader(context, l10n.settingsAnalytics),
                SwitchListTile(
                  title: Text(l10n.settingsAnalytics),
                  subtitle: Text(l10n.settingsAnalyticsDescription),
                  value: _analyticsEnabled,
                  onChanged: (value) {
                    setState(() => _analyticsEnabled = value);
                  },
                ),
                const Divider(),

                // Account section
                _buildSectionHeader(context, l10n.settingsAccount),
                if (_currentUser != null) ...[
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Text(
                        _currentUser!.name.isNotEmpty
                            ? _currentUser!.name[0].toUpperCase()
                            : '?',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ),
                    title: Text(_currentUser!.name),
                    subtitle: Text(_currentUser!.email),
                  ),
                ],
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(l10n.signOut),
                  onTap: _handleSignOut,
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(l10n.settingsPrivacyPolicy),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () {
                    // TODO: Open privacy policy URL
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.article_outlined),
                  title: Text(l10n.settingsTermsOfService),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () {
                    // TODO: Open terms of service URL
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline, color: AppColors.error),
                  title: Text(
                    l10n.settingsDeleteAccount,
                    style: TextStyle(color: AppColors.error),
                  ),
                  onTap: _showDeleteAccountDialog,
                ),
                const Divider(),

                // About section
                _buildSectionHeader(context, l10n.settingsAbout),
                ListTile(
                  title: Text(l10n.settingsVersion('1.0.0')),
                  subtitle: const Text('Build 1'),
                  onTap: _handleVersionTap,
                ),
                const SizedBox(height: 32),
              ],
            ),
    );
  }

  Widget _buildDeviceTile(BuildContext context, L10n l10n) {
    if (_device == null) {
      return ListTile(
        leading: Icon(Icons.bluetooth_disabled, color: AppColors.textHint),
        title: Text(l10n.noDevicePaired),
        subtitle: Text(l10n.connectDeviceHint),
        trailing: FilledButton(
          onPressed: () {
            // TODO: Navigate to device pairing
          },
          child: Text(l10n.pairDevice),
        ),
      );
    }

    return ListTile(
      leading: Icon(
        Icons.bluetooth_connected,
        color: _device!.isLowBattery ? AppColors.warning : AppColors.success,
      ),
      title: Text(_device!.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getBatteryIcon(_device!.batteryLevel),
                size: 14,
                color: _device!.isLowBattery
                    ? AppColors.warning
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                l10n.batteryLevel(_device!.batteryLevel),
                style: TextStyle(
                  color: _device!.isLowBattery
                      ? AppColors.warning
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (_device!.firmwareVersion != null)
            Text(
              '${l10n.firmware}: ${_device!.firmwareVersion}',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showDeviceDetails(context, l10n),
    );
  }

  IconData _getBatteryIcon(int level) {
    if (level >= 90) return Icons.battery_full;
    if (level >= 70) return Icons.battery_6_bar;
    if (level >= 50) return Icons.battery_4_bar;
    if (level >= 30) return Icons.battery_3_bar;
    if (level >= 20) return Icons.battery_2_bar;
    return Icons.battery_1_bar;
  }

  void _showDeviceDetails(BuildContext context, L10n l10n) {
    if (_device == null) return;

    showModalBottomSheet(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.bluetooth_connected,
                    color: AppColors.primary, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _device!.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildDeviceDetailRow(
              context,
              Icons.battery_std,
              l10n.batteryLevel(_device!.batteryLevel),
            ),
            const SizedBox(height: 12),
            if (_device!.firmwareVersion != null) ...[
              _buildDeviceDetailRow(
                context,
                Icons.system_update,
                '${l10n.firmware}: ${_device!.firmwareVersion}',
              ),
              const SizedBox(height: 12),
            ],
            _buildDeviceDetailRow(
              context,
              Icons.calendar_today,
              l10n.pairedOn(_formatDate(_device!.pairedAt)),
            ),
            const SizedBox(height: 12),
            _buildDeviceDetailRow(
              context,
              Icons.access_time,
              l10n.lastSeen(_formatDateTime(_device!.lastSeen)),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _showUnpairDialog(context, l10n),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error),
                ),
                child: Text(l10n.unpairDevice),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceDetailRow(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  String _formatDateTime(DateTime dateTime) {
    final date = _formatDate(dateTime);
    final time = '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }

  void _showUnpairDialog(BuildContext context, L10n l10n) {
    Navigator.pop(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.unpairDevice),
        content: const Text(
          'Are you sure you want to unpair this device? '
          'You will need to pair it again to receive fall alerts.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _unpairDevice();
            },
            child: Text(
              l10n.unpairDevice,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _unpairDevice() async {
    if (_device == null) return;

    final deviceRepo = context.read<DeviceRepository>();

    try {
      await deviceRepo.unpairDevice(_device!.id);
      setState(() => _device = null);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Device unpaired')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _handleSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(L10n.of(context)!.signOut),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(L10n.of(context)!.signOut),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final authRepo = context.read<AuthRepository>();
      await authRepo.signOut();

      // TODO: Navigate to login screen
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signed out')),
        );
      }
    }
  }

  void _showDeleteAccountDialog() {
    final l10n = L10n.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsDeleteAccount),
        content: const Text(
          'Are you sure you want to delete your account? '
          'This action cannot be undone and all your data will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteAccount();
            },
            child: Text(
              l10n.settingsDeleteAccount,
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    final authRepo = context.read<AuthRepository>();

    try {
      await authRepo.deleteAccount();

      // TODO: Navigate to login screen
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _handleVersionTap() {
    final now = DateTime.now();

    if (_lastTapTime != null && now.difference(_lastTapTime!).inSeconds > 2) {
      _versionTapCount = 0;
    }

    _lastTapTime = now;
    _versionTapCount++;

    if (_versionTapCount >= 5) {
      _versionTapCount = 0;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const DebugMenuScreen(),
        ),
      );
    } else if (_versionTapCount >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${5 - _versionTapCount} more taps for debug menu'),
          duration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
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
}
