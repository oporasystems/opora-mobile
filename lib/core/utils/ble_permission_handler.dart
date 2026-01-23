import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

class BlePermissionHandler {
  /// Requests all required BLE permissions.
  /// Returns true if all permissions are granted.
  static Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final statuses = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.location,
      ].request();

      return statuses.values.every(
        (status) => status.isGranted || status.isLimited,
      );
    } else if (Platform.isIOS) {
      final status = await Permission.bluetooth.request();
      return status.isGranted || status.isLimited;
    }
    return false;
  }

  /// Check if all BLE permissions are already granted.
  static Future<bool> hasPermissions() async {
    if (Platform.isAndroid) {
      return await Permission.bluetoothScan.isGranted &&
          await Permission.bluetoothConnect.isGranted;
    } else if (Platform.isIOS) {
      return await Permission.bluetooth.isGranted;
    }
    return false;
  }
}
