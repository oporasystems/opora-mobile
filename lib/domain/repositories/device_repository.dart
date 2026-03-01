import '../models/models.dart';

/// Device repository interface for managing fall detection devices.
abstract class DeviceRepository {
  /// Get device by ID.
  Future<Device?> getDevice(String id);

  /// Get device for a wearer.
  Future<Device?> getDeviceForWearer(String wearerId);

  /// Stream device data (for real-time updates).
  Stream<Device?> watchDevice(String id);

  /// Stream device for wearer.
  Stream<Device?> watchDeviceForWearer(String wearerId);

  /// Register a new device after BLE pairing.
  Future<Device> registerDevice({
    required String bleDeviceId,
    required String name,
    required String wearerId,
    int batteryLevel = 100,
    String? firmwareVersion,
  });

  /// Update device data (battery level, last seen, etc.).
  Future<Device> updateDevice(Device device);

  /// Update device battery level and last seen timestamp.
  Future<void> updateDeviceStatus({
    required String deviceId,
    required int batteryLevel,
  });

  /// Unpair device from wearer.
  Future<void> unpairDevice(String deviceId);
}
