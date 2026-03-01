import 'dart:developer' as dev;
import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

enum BlePermissionResult {
  granted,
  denied,
  permanentlyDenied,
}

class BlePermissionHandler {
  static void _log(String message) {
    dev.log(message, name: 'Permissions');
  }

  /// Requests all required BLE permissions.
  /// Returns [BlePermissionResult] indicating the result.
  static Future<BlePermissionResult> requestPermissions() async {
    if (Platform.isAndroid) {
      return _requestAndroidPermissions();
    } else if (Platform.isIOS) {
      // On iOS, CoreBluetooth shows its own permission dialog when we first
      // start scanning. permission_handler often returns denied/permanentlyDenied
      // even when the dialog hasn't been shown yet.
      // So we just return granted and let flutter_blue_plus handle it.
      _log('iOS: CoreBluetooth will handle permissions');
      return BlePermissionResult.granted;
    }
    return BlePermissionResult.denied;
  }

  static Future<BlePermissionResult> _requestAndroidPermissions() async {
    _log('Android: requesting bluetoothScan, bluetoothConnect');

    final statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ].request();

    for (final entry in statuses.entries) {
      _log('  ${entry.key}: ${entry.value}');
    }

    // Check if any permission is permanently denied
    if (statuses.values.any((s) => s.isPermanentlyDenied)) {
      _log('Android: some permissions permanently denied');
      return BlePermissionResult.permanentlyDenied;
    }

    // Check if all are granted
    if (statuses.values.every((s) => s.isGranted || s.isLimited)) {
      _log('Android: all permissions granted');
      return BlePermissionResult.granted;
    }

    _log('Android: some permissions denied');
    return BlePermissionResult.denied;
  }

  /// Opens app settings so user can grant permissions manually.
  static Future<bool> openSettings() {
    _log('Opening app settings');
    return openAppSettings();
  }
}
