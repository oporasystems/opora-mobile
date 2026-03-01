import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ble_permission_handler.dart';
import '../../../features/ble/data/models/discovered_device.dart';
import '../../../features/ble/presentation/bloc/ble_device_bloc.dart';
import '../../../features/ble/presentation/bloc/ble_device_event.dart';
import '../../../features/ble/presentation/bloc/ble_device_state.dart';
import '../../../l10n/app_localizations.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _radarController;
  late final AnimationController _successController;
  late final Animation<double> _successScale;
  late final Animation<double> _successOpacity;

  bool _permissionDenied = false;
  bool _permissionPermanentlyDenied = false;
  bool _navigating = false;
  BleDeviceState? _pendingNavigation;

  @override
  void initState() {
    super.initState();

    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _successScale = CurvedAnimation(
      parent: _successController,
      curve: Curves.elasticOut,
    );
    _successOpacity = CurvedAnimation(
      parent: _successController,
      curve: Curves.easeIn,
    );

    _initBle();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final pending = _pendingNavigation;
      if (pending != null) {
        _pendingNavigation = null;
        _doNavigate(pending);
      }
    }
  }

  Future<void> _initBle() async {
    final result = await BlePermissionHandler.requestPermissions();
    if (!mounted) return;

    switch (result) {
      case BlePermissionResult.granted:
        _startScan();
      case BlePermissionResult.denied:
        setState(() => _permissionDenied = true);
      case BlePermissionResult.permanentlyDenied:
        setState(() => _permissionPermanentlyDenied = true);
    }
  }

  void _startScan() {
    setState(() {
      _permissionDenied = false;
      _permissionPermanentlyDenied = false;
    });
    context.read<BleDeviceBloc>().add(BleStartScanRequested());
  }

  void _connectTo(DiscoveredDevice device) {
    context.read<BleDeviceBloc>().add(BleConnectToDeviceRequested(device));
  }

  Future<void> _onConnected(BleDeviceState state) async {
    if (_navigating) return;
    _navigating = true;

    await _successController.forward();
    if (!mounted) return;

    // On iOS the system "Pair" alert puts the app into `inactive`.
    // Defer navigation until the user dismisses the alert and app resumes.
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      _pendingNavigation = state;
      return;
    }

    _doNavigate(state);
  }

  void _doNavigate(BleDeviceState state) {
    if (!mounted) return;
    final device = state.connection?.device;
    final deviceId = device?.remoteId.str ?? '';
    final deviceName =
        Uri.encodeComponent(device?.platformName ?? 'Opora Device');
    context.go('/create-account?deviceId=${Uri.encodeComponent(deviceId)}'
        '&deviceName=$deviceName');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _radarController.dispose();
    _successController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return BlocConsumer<BleDeviceBloc, BleDeviceState>(
      listenWhen: (prev, curr) => curr.status != prev.status,
      listener: (context, state) {
        if (state.status == BleStatus.connected) {
          _onConnected(state);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(l10n.pairingTitle),
            leading: BackButton(onPressed: () => context.go('/setup')),
          ),
          body: _buildBody(context, state, l10n),
        );
      },
    );
  }

  Widget _buildBody(
      BuildContext context, BleDeviceState state, L10n l10n) {
    // Permission errors
    if (_permissionPermanentlyDenied) {
      return _buildErrorState(
        icon: Icons.bluetooth_disabled_rounded,
        title: l10n.permissionsDenied,
        subtitle: l10n.pairingPermissionHint,
        actionLabel: l10n.openSettings,
        onAction: () async {
          await BlePermissionHandler.openSettings();
        },
        l10n: l10n,
      );
    }

    if (_permissionDenied) {
      return _buildErrorState(
        icon: Icons.bluetooth_disabled_rounded,
        title: l10n.permissionsRequired,
        subtitle: l10n.pairingPermissionHint,
        actionLabel: l10n.pairingRetry,
        onAction: _initBle,
        l10n: l10n,
      );
    }

    // BLE state errors
    if (state.status == BleStatus.bluetoothOff) {
      return _buildErrorState(
        icon: Icons.bluetooth_disabled_rounded,
        title: l10n.pairingBluetoothOff,
        subtitle: l10n.pairingBluetoothOffHint,
        actionLabel: l10n.pairingRetry,
        onAction: _startScan,
        l10n: l10n,
      );
    }

    if (state.status == BleStatus.error) {
      return _buildErrorState(
        icon: Icons.error_outline_rounded,
        title: l10n.pairingError,
        subtitle: state.errorMessage ?? '',
        actionLabel: l10n.pairingRetry,
        onAction: _startScan,
        l10n: l10n,
      );
    }

    // Success
    if (state.status == BleStatus.connected) {
      return _buildSuccessState(state, l10n);
    }

    // Connecting
    if (state.status == BleStatus.connecting) {
      return _buildConnectingState(state, l10n);
    }

    // Scanning / idle
    return _buildScanningState(state, l10n);
  }

  // ---------------------------------------------------------------------------
  // Scanning state
  // ---------------------------------------------------------------------------

  Widget _buildScanningState(BleDeviceState state, L10n l10n) {
    final isScanning = state.status == BleStatus.scanning;
    final devices = state.discoveredDevices;

    return Column(
      children: [
        const SizedBox(height: 32),
        _buildRadar(isScanning),
        const SizedBox(height: 16),
        Text(
          isScanning ? l10n.scanning : l10n.pairingReady,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 32),
        if (devices.isEmpty && isScanning)
          Expanded(child: _buildSearchingPlaceholder(l10n))
        else if (devices.isEmpty && !isScanning)
          Expanded(child: _buildNoDevicesPlaceholder(l10n))
        else
          Expanded(child: _buildDeviceList(devices, l10n)),
        Padding(
          padding: const EdgeInsets.all(24),
          child: isScanning
              ? OutlinedButton(
                  onPressed: () =>
                      context.read<BleDeviceBloc>().add(BleStopScanRequested()),
                  child: Text(l10n.pairingStop),
                )
              : FilledButton.icon(
                  onPressed: _startScan,
                  icon: const Icon(Icons.radar),
                  label: Text(l10n.scanForDevices),
                ),
        ),
      ],
    );
  }

  Widget _buildRadar(bool active) {
    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (active) ...[
            _RadarRing(controller: _radarController, offset: 0.0),
            _RadarRing(controller: _radarController, offset: 0.33),
            _RadarRing(controller: _radarController, offset: 0.66),
          ] else
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.08),
              ),
            ),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.primary : AppColors.border,
            ),
            child: Icon(
              Icons.sensors_rounded,
              size: 36,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchingPlaceholder(L10n l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 40, color: AppColors.border),
          const SizedBox(height: 12),
          Text(
            l10n.pairingSearching,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDevicesPlaceholder(L10n l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bluetooth_searching, size: 40, color: AppColors.border),
          const SizedBox(height: 12),
          Text(
            l10n.pairingNoDevices,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceList(List<DiscoveredDevice> devices, L10n l10n) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: devices.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final device = devices[index];
        return _DeviceCard(
          device: device,
          onTap: () => _connectTo(device),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Connecting state
  // ---------------------------------------------------------------------------

  Widget _buildConnectingState(BleDeviceState state, L10n l10n) {
    final deviceName = state.discoveredDevices.isNotEmpty
        ? state.discoveredDevices.first.name
        : '';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.connecting,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (deviceName.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              deviceName,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Success state
  // ---------------------------------------------------------------------------

  Widget _buildSuccessState(BleDeviceState state, L10n l10n) {
    final deviceName = state.connection?.device.platformName ?? '';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: _successScale,
            child: FadeTransition(
              opacity: _successOpacity,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success.withValues(alpha: 0.15),
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 52,
                  color: AppColors.success,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.pairingSuccess,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (deviceName.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(deviceName, style: TextStyle(color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Error state
  // ---------------------------------------------------------------------------

  Widget _buildErrorState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onAction,
    required L10n l10n,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.error.withValues(alpha: 0.1),
              ),
              child: Icon(icon, size: 40, color: AppColors.error),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 32),
            FilledButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Radar ring widget
// ---------------------------------------------------------------------------

class _RadarRing extends StatelessWidget {
  final AnimationController controller;
  final double offset;

  const _RadarRing({required this.controller, required this.offset});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = (controller.value + offset) % 1.0;
        final scale = 0.3 + t * 0.7;
        final opacity = (1.0 - t).clamp(0.0, 1.0);

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: opacity * 0.5),
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Device card
// ---------------------------------------------------------------------------

class _DeviceCard extends StatelessWidget {
  final DiscoveredDevice device;
  final VoidCallback onTap;

  const _DeviceCard({required this.device, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bars = _signalBars(device.rssi);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primarySurface,
                ),
                child: Icon(
                  Icons.sensors_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name.isNotEmpty ? device.name : device.remoteId,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      device.remoteId,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _SignalIcon(bars: bars),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _signalBars(int rssi) {
    if (rssi > -60) return 3;
    if (rssi > -75) return 2;
    return 1;
  }
}

class _SignalIcon extends StatelessWidget {
  final int bars;

  const _SignalIcon({required this.bars});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        _bar(active: bars >= 1, height: 8),
        const SizedBox(width: 2),
        _bar(active: bars >= 2, height: 12),
        const SizedBox(width: 2),
        _bar(active: bars >= 3, height: 16),
      ],
    );
  }

  Widget _bar({required bool active, required double height}) {
    return Container(
      width: 4,
      height: height,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.border,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
