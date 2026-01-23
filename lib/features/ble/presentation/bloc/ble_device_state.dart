import 'package:equatable/equatable.dart';

import '../../data/models/ble_device_connection.dart';
import '../../data/models/discovered_device.dart';

enum BleStatus {
  initial,
  bluetoothOff,
  scanning,
  scanComplete,
  connecting,
  connected,
  disconnected,
  error,
}

class BleDeviceState extends Equatable {
  final BleStatus status;
  final List<DiscoveredDevice> discoveredDevices;
  final BleDeviceConnection? connection;
  final Map<String, List<int>> lastNotificationValues;
  final Map<String, List<int>> lastReadValues;
  final String? errorMessage;

  const BleDeviceState({
    this.status = BleStatus.initial,
    this.discoveredDevices = const [],
    this.connection,
    this.lastNotificationValues = const {},
    this.lastReadValues = const {},
    this.errorMessage,
  });

  bool get isConnected => status == BleStatus.connected && connection != null;
  bool get isScanning => status == BleStatus.scanning;

  BleDeviceState copyWith({
    BleStatus? status,
    List<DiscoveredDevice>? discoveredDevices,
    BleDeviceConnection? connection,
    bool clearConnection = false,
    Map<String, List<int>>? lastNotificationValues,
    Map<String, List<int>>? lastReadValues,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BleDeviceState(
      status: status ?? this.status,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      connection: clearConnection ? null : (connection ?? this.connection),
      lastNotificationValues:
          lastNotificationValues ?? this.lastNotificationValues,
      lastReadValues: lastReadValues ?? this.lastReadValues,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        discoveredDevices,
        connection,
        lastNotificationValues,
        lastReadValues,
        errorMessage,
      ];
}
