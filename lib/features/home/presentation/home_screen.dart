import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import '../../../l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Device? _device;
  List<FallEvent> _recentEvents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authRepo = context.read<AuthRepository>();
    final deviceRepo = context.read<DeviceRepository>();
    final eventRepo = context.read<EventRepository>();

    final user = await authRepo.getCurrentUser();

    if (user != null && user.role == UserRole.wearer) {
      final device = await deviceRepo.getDeviceForWearer(user.id);
      final events = await eventRepo.getEventsForWearer(user.id, limit: 5);

      setState(() {
        _device = device;
        _recentEvents = events;
        _isLoading = false;
      });

      // Subscribe to device updates
      deviceRepo.watchDeviceForWearer(user.id).listen((device) {
        if (mounted) {
          setState(() => _device = device);
        }
      });

      // Subscribe to event updates
      eventRepo.watchEventsForWearer(user.id, limit: 5).listen((events) {
        if (mounted) {
          setState(() => _recentEvents = events);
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
        title: Text(l10n.appTitle),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildStatusCard(context, l10n),
                    const SizedBox(height: 16),
                    _buildRecentEventsCard(context, l10n),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatusCard(BuildContext context, L10n l10n) {
    final isConnected = _device != null;
    final batteryLevel = _device?.batteryLevel ?? 0;
    final isLowBattery = _device?.isLowBattery ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isConnected
                    ? (isLowBattery
                        ? AppColors.warning.withValues(alpha: 0.1)
                        : AppColors.success.withValues(alpha: 0.1))
                    : AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isConnected
                    ? (isLowBattery ? Icons.battery_alert : Icons.check_circle)
                    : Icons.bluetooth_disabled,
                size: 40,
                color: isConnected
                    ? (isLowBattery ? AppColors.warning : AppColors.success)
                    : AppColors.error,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isConnected
                  ? (isLowBattery ? l10n.lowBattery : l10n.allGood)
                  : l10n.deviceDisconnected,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            if (isConnected) ...[
              Text(
                _device!.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getBatteryIcon(batteryLevel),
                    size: 16,
                    color: isLowBattery ? AppColors.warning : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.batteryLevel(batteryLevel),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              isLowBattery ? AppColors.warning : AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ] else
              Text(
                l10n.connectDeviceHint,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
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

  Widget _buildRecentEventsCard(BuildContext context, L10n l10n) {
    return Card(
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          title: Row(
            children: [
              Text(
                l10n.recentEvents,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_recentEvents.any((e) => e.isNew)) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_recentEvents.where((e) => e.isNew).length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          initiallyExpanded: _recentEvents.isNotEmpty,
          children: [
            if (_recentEvents.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.noEvents,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentEvents.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final event = _recentEvents[index];
                  return _buildEventTile(context, event, l10n);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventTile(BuildContext context, FallEvent event, L10n l10n) {
    final statusColor = switch (event.status) {
      EventStatus.newEvent => AppColors.error,
      EventStatus.acknowledged => AppColors.warning,
      EventStatus.resolved => AppColors.success,
    };

    final statusIcon = switch (event.status) {
      EventStatus.newEvent => Icons.warning_amber,
      EventStatus.acknowledged => Icons.visibility,
      EventStatus.resolved => Icons.check_circle_outline,
    };

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(statusIcon, color: statusColor, size: 20),
      ),
      title: Text(l10n.fallDetected),
      subtitle: Text(_formatEventTime(event.timestamp, l10n)),
      trailing: event.isNew
          ? Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
            )
          : null,
      onTap: () {
        // TODO: Navigate to event details
      },
    );
  }

  String _formatEventTime(DateTime timestamp, L10n l10n) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) {
      return l10n.justNow;
    } else if (diff.inHours < 1) {
      return l10n.minutesAgo(diff.inMinutes);
    } else if (diff.inDays < 1) {
      return l10n.hoursAgo(diff.inHours);
    } else if (diff.inDays < 7) {
      return l10n.daysAgo(diff.inDays);
    } else {
      return '${timestamp.day}.${timestamp.month}.${timestamp.year}';
    }
  }
}
