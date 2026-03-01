import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import 'mock_data_store.dart';

class MockDeviceRepository implements DeviceRepository {
  final MockDataStore _store;

  MockDeviceRepository({MockDataStore? store}) : _store = store ?? MockDataStore();

  @override
  Future<Device?> getDevice(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getDevice(id);
  }

  @override
  Future<Device?> getDeviceForWearer(String wearerId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getDeviceForWearer(wearerId);
  }

  @override
  Stream<Device?> watchDevice(String id) {
    return _store.watchDevice(id);
  }

  @override
  Stream<Device?> watchDeviceForWearer(String wearerId) {
    return _store.watchDeviceForWearer(wearerId);
  }

  @override
  Future<Device> registerDevice({
    required String bleDeviceId,
    required String name,
    required String wearerId,
    int batteryLevel = 100,
    String? firmwareVersion,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final now = DateTime.now();
    final device = Device(
      id: bleDeviceId,
      name: name,
      batteryLevel: batteryLevel,
      firmwareVersion: firmwareVersion,
      lastSeen: now,
      pairedAt: now,
      wearerId: wearerId,
    );

    _store.setDevice(device);

    // Update wearer with device ID
    final wearer = _store.getWearer(wearerId);
    if (wearer != null) {
      _store.setWearer(wearer.copyWith(deviceId: bleDeviceId));
    }

    return device;
  }

  @override
  Future<Device> updateDevice(Device device) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _store.setDevice(device);
    return device;
  }

  @override
  Future<void> updateDeviceStatus({
    required String deviceId,
    required int batteryLevel,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));

    final device = _store.getDevice(deviceId);
    if (device != null) {
      _store.setDevice(device.copyWith(
        batteryLevel: batteryLevel,
        lastSeen: DateTime.now(),
      ));
    }
  }

  @override
  Future<void> unpairDevice(String deviceId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final device = _store.getDevice(deviceId);
    if (device != null) {
      // Clear device ID from wearer
      final wearer = _store.getWearer(device.wearerId);
      if (wearer != null) {
        _store.setWearer(wearer.copyWith(clearDeviceId: true));
      }

      _store.removeDevice(deviceId);
    }
  }
}
