import 'package:equatable/equatable.dart';

import '../../data/coordinator/ble_device_coordinator.dart';
import '../../data/models/ble_device_connection.dart';
import '../../data/models/discovered_device.dart';

abstract class BleDeviceEvent extends Equatable {
  const BleDeviceEvent();

  @override
  List<Object?> get props => [];
}

/// User initiates a scan for FallDetector devices.
class BleStartScanRequested extends BleDeviceEvent {}

/// User stops the scan.
class BleStopScanRequested extends BleDeviceEvent {}

/// User taps on a discovered device to connect.
class BleConnectToDeviceRequested extends BleDeviceEvent {
  final DiscoveredDevice device;
  const BleConnectToDeviceRequested(this.device);

  @override
  List<Object?> get props => [device];
}

/// User disconnects intentionally.
class BleDisconnectRequested extends BleDeviceEvent {}

/// Subscribe to a specific characteristic's notifications.
class BleSubscribeToCharacteristic extends BleDeviceEvent {
  final String characteristicUuid;
  const BleSubscribeToCharacteristic(this.characteristicUuid);

  @override
  List<Object?> get props => [characteristicUuid];
}

/// Write data to a characteristic.
class BleWriteCharacteristic extends BleDeviceEvent {
  final String characteristicUuid;
  final List<int> data;
  const BleWriteCharacteristic({
    required this.characteristicUuid,
    required this.data,
  });

  @override
  List<Object?> get props => [characteristicUuid, data];
}

/// Read data from a characteristic.
class BleReadCharacteristic extends BleDeviceEvent {
  final String characteristicUuid;
  const BleReadCharacteristic(this.characteristicUuid);

  @override
  List<Object?> get props => [characteristicUuid];
}

// --- Internal events (from coordinator streams) ---

class BleDevicesUpdated extends BleDeviceEvent {
  final List<DiscoveredDevice> devices;
  const BleDevicesUpdated(this.devices);

  @override
  List<Object?> get props => [devices];
}

class BleStatusChanged extends BleDeviceEvent {
  final BleCoordinatorStatus status;
  const BleStatusChanged(this.status);

  @override
  List<Object?> get props => [status];
}

class BleConnectionUpdated extends BleDeviceEvent {
  final BleDeviceConnection? connection;
  const BleConnectionUpdated(this.connection);

  @override
  List<Object?> get props => [connection];
}

class BleNotificationReceived extends BleDeviceEvent {
  final BleCharacteristicNotification notification;
  const BleNotificationReceived(this.notification);

  @override
  List<Object?> get props => [notification.characteristicUuid];
}
