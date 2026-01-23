import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../../core/constants/ble_constants.dart';

class BleReconnectionHandler {
  int _attempts = 0;
  Timer? _reconnectionTimer;
  bool _cancelled = false;

  void reset() {
    _attempts = 0;
    _cancelled = false;
    _reconnectionTimer?.cancel();
  }

  void cancel() {
    _cancelled = true;
    _reconnectionTimer?.cancel();
  }

  void attemptReconnection({
    required BluetoothDevice device,
    required Future<void> Function(BluetoothDevice) onReconnected,
    required void Function() onFailed,
  }) {
    if (_cancelled) return;

    if (_attempts >= BleConstants.maxReconnectionAttempts) {
      onFailed();
      return;
    }

    _reconnectionTimer = Timer(
      const Duration(seconds: BleConstants.reconnectionDelaySeconds),
      () async {
        if (_cancelled) return;
        _attempts++;

        try {
          await device.connect(
            timeout:
                const Duration(seconds: BleConstants.connectionTimeoutSeconds),
            autoConnect: false,
          );
          if (!_cancelled) {
            await onReconnected(device);
          }
        } catch (_) {
          attemptReconnection(
            device: device,
            onReconnected: onReconnected,
            onFailed: onFailed,
          );
        }
      },
    );
  }
}
