import 'package:equatable/equatable.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleDeviceConnection extends Equatable {
  final BluetoothDevice device;
  final List<BluetoothService> services;
  final Map<String, BluetoothCharacteristic> characteristicsByUuid;

  const BleDeviceConnection({
    required this.device,
    required this.services,
    required this.characteristicsByUuid,
  });

  /// Get a characteristic by its UUID string (lowercase).
  BluetoothCharacteristic? getCharacteristic(String uuid) {
    return characteristicsByUuid[uuid.toLowerCase()];
  }

  /// All characteristics that support notifications.
  List<BluetoothCharacteristic> get notifiableCharacteristics {
    return characteristicsByUuid.values
        .where((c) => c.properties.notify || c.properties.indicate)
        .toList();
  }

  /// All characteristics that support writing.
  List<BluetoothCharacteristic> get writableCharacteristics {
    return characteristicsByUuid.values
        .where((c) => c.properties.write || c.properties.writeWithoutResponse)
        .toList();
  }

  /// All characteristics that support reading.
  List<BluetoothCharacteristic> get readableCharacteristics {
    return characteristicsByUuid.values
        .where((c) => c.properties.read)
        .toList();
  }

  @override
  List<Object?> get props => [device.remoteId.str, services.length];
}
