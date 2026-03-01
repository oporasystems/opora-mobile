import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/utils/ble_permission_handler.dart';
import 'features/ble/presentation/bloc/ble_device_bloc.dart';
import 'features/ble/presentation/bloc/ble_device_event.dart';
import 'features/ble/presentation/bloc/ble_device_state.dart';

class OporaApp extends StatelessWidget {
  const OporaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Opora',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const _HomePage(),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return BlocListener<BleDeviceBloc, BleDeviceState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        dev.log('BLE status changed: ${state.status}', name: 'UI');
        switch (state.status) {
          case BleStatus.connected:
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('FallDetector connected'),
                behavior: SnackBarBehavior.floating,
              ),
            );
            break;
          case BleStatus.bluetoothOff:
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Bluetooth is off'),
                behavior: SnackBarBehavior.floating,
              ),
            );
            break;
          case BleStatus.error:
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Connection error'),
                behavior: SnackBarBehavior.floating,
              ),
            );
            break;
          default:
            break;
        }
      },
      child: BlocListener<BleDeviceBloc, BleDeviceState>(
        listenWhen: (previous, current) =>
            current.discoveredDevices.isNotEmpty &&
            previous.discoveredDevices.isEmpty &&
            current.status == BleStatus.scanning,
        listener: (context, state) {
          dev.log('Auto-connecting to: ${state.discoveredDevices.first.name} (${state.discoveredDevices.first.remoteId})', name: 'UI');
          context
              .read<BleDeviceBloc>()
              .add(BleConnectToDeviceRequested(state.discoveredDevices.first));
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Opora'),
          ),
          body: Center(
            child: BlocBuilder<BleDeviceBloc, BleDeviceState>(
              builder: (context, state) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _statusText(state.status),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: state.isScanning
                          ? null
                          : () => _startScan(context),
                      icon: state.isScanning
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.bluetooth_searching),
                      label: Text(
                        state.isScanning ? 'Scanning...' : 'Scan for device',
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _startScan(BuildContext context) async {
    dev.log('Scan button pressed, requesting permissions...', name: 'UI');
    final result = await BlePermissionHandler.requestPermissions();
    dev.log('Permission result: $result', name: 'UI');

    if (!context.mounted) return;

    switch (result) {
      case BlePermissionResult.granted:
        context.read<BleDeviceBloc>().add(BleStartScanRequested());
        break;

      case BlePermissionResult.denied:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bluetooth permissions required'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;

      case BlePermissionResult.permanentlyDenied:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Bluetooth permissions denied. Open settings?'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Settings',
              onPressed: () => BlePermissionHandler.openSettings(),
            ),
          ),
        );
        break;
    }
  }

  String _statusText(BleStatus status) {
    switch (status) {
      case BleStatus.initial:
        return 'Press the button to find your device';
      case BleStatus.scanning:
        return 'Looking for FallDetector...';
      case BleStatus.connecting:
        return 'Connecting...';
      case BleStatus.connected:
        return 'Connected';
      case BleStatus.disconnected:
        return 'Disconnected';
      case BleStatus.bluetoothOff:
        return 'Bluetooth is off';
      case BleStatus.error:
        return 'Error occurred';
      case BleStatus.scanComplete:
        return 'Scan complete';
    }
  }
}
