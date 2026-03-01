import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import '../../../l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<FallEvent> _events = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authRepo = context.read<AuthRepository>();
    final eventRepo = context.read<EventRepository>();
    final userRepo = context.read<UserRepository>();

    final user = await authRepo.getCurrentUser();

    if (user != null) {
      // For wearer, get their own events
      // For caregiver, get events of their wearer
      final wearerId = user.role == UserRole.wearer ? user.id : null;

      if (wearerId != null) {
        final events = await eventRepo.getEventsForWearer(wearerId);

        setState(() {
          _events = events;
          _isLoading = false;
        });

        // Subscribe to event updates
        eventRepo.watchEventsForWearer(wearerId).listen((events) {
          if (mounted) {
            setState(() => _events = events);
          }
        });
      } else {
        // Caregiver - need to get wearer's events
        if (!mounted) return;
        final caregiver = await userRepo.getCaregiver(user.id);
        if (caregiver?.wearerId != null) {
          final events = await eventRepo.getEventsForWearer(caregiver!.wearerId!);
          setState(() {
            _events = events;
            _isLoading = false;
          });

          eventRepo.watchEventsForWearer(caregiver.wearerId!).listen((events) {
            if (mounted) {
              setState(() => _events = events);
            }
          });
        } else {
          setState(() => _isLoading = false);
        }
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabHistory),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _events.isEmpty
              ? _buildEmptyState(context, l10n)
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _events.length,
                    itemBuilder: (context, index) {
                      final event = _events[index];
                      return _buildEventCard(context, event, l10n);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context, L10n l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noEvents,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, FallEvent event, L10n l10n) {
    final statusColor = switch (event.status) {
      EventStatus.newEvent => AppColors.error,
      EventStatus.acknowledged => AppColors.warning,
      EventStatus.resolved => AppColors.success,
    };

    final statusText = switch (event.status) {
      EventStatus.newEvent => l10n.eventStatusNew,
      EventStatus.acknowledged => l10n.eventStatusAcknowledged,
      EventStatus.resolved => l10n.eventStatusResolved,
    };

    final statusIcon = switch (event.status) {
      EventStatus.newEvent => Icons.warning_amber,
      EventStatus.acknowledged => Icons.visibility,
      EventStatus.resolved => Icons.check_circle_outline,
    };

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: () => _showEventDetails(context, event, l10n),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: statusColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.fallDetected,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDateTime(event.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final date = '${dateTime.day.toString().padLeft(2, '0')}.'
        '${dateTime.month.toString().padLeft(2, '0')}.'
        '${dateTime.year}';
    final time = '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }

  void _showEventDetails(BuildContext context, FallEvent event, L10n l10n) {
    final statusColor = switch (event.status) {
      EventStatus.newEvent => AppColors.error,
      EventStatus.acknowledged => AppColors.warning,
      EventStatus.resolved => AppColors.success,
    };

    final statusText = switch (event.status) {
      EventStatus.newEvent => l10n.eventStatusNew,
      EventStatus.acknowledged => l10n.eventStatusAcknowledged,
      EventStatus.resolved => l10n.eventStatusResolved,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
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
                    Icon(Icons.warning_amber, color: statusColor, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.fallDetected,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildDetailRow(
                  context,
                  Icons.access_time,
                  'Time',
                  _formatDateTime(event.timestamp),
                ),
                const SizedBox(height: 12),
                _buildDetailRow(
                  context,
                  Icons.speed,
                  'Acceleration',
                  '${event.acceleration.toStringAsFixed(2)} g',
                ),
                if (event.hasLocation) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    context,
                    Icons.location_on,
                    'Location',
                    '${event.latitude!.toStringAsFixed(4)}, ${event.longitude!.toStringAsFixed(4)}',
                  ),
                ],
                if (event.acknowledgedAt != null) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    context,
                    Icons.visibility,
                    'Acknowledged',
                    _formatDateTime(event.acknowledgedAt!),
                  ),
                ],
                if (event.resolvedAt != null) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    context,
                    Icons.check_circle_outline,
                    'Resolved',
                    _formatDateTime(event.resolvedAt!),
                  ),
                ],
                const SizedBox(height: 24),
                if (event.isNew || event.isAcknowledged)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => _handleEventAction(context, event),
                      child: Text(
                        event.isNew ? 'Acknowledge' : 'Mark as resolved',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Text(
          '$label:',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Future<void> _handleEventAction(BuildContext context, FallEvent event) async {
    final eventRepo = context.read<EventRepository>();
    final authRepo = context.read<AuthRepository>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    navigator.pop();

    try {
      if (event.isNew) {
        final user = await authRepo.getCurrentUser();
        if (user != null) {
          await eventRepo.acknowledgeEvent(
            eventId: event.id,
            caregiverId: user.id,
          );
        }
      } else if (event.isAcknowledged) {
        await eventRepo.resolveEvent(event.id);
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}
