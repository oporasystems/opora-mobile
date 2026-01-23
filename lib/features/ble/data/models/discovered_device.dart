import 'package:equatable/equatable.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class DiscoveredDevice extends Equatable {
  final BluetoothDevice device;
  final String name;
  final int rssi;
  final DateTime discoveredAt;

  const DiscoveredDevice({
    required this.device,
    required this.name,
    required this.rssi,
    required this.discoveredAt,
  });

  factory DiscoveredDevice.fromScanResult(ScanResult result) {
    return DiscoveredDevice(
      device: result.device,
      name: result.advertisementData.advName,
      rssi: result.rssi,
      discoveredAt: DateTime.now(),
    );
  }

  String get remoteId => device.remoteId.str;

  @override
  List<Object?> get props => [remoteId, name, rssi];
}
