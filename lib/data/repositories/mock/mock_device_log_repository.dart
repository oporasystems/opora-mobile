import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import 'mock_data_store.dart';

class MockDeviceLogRepository implements DeviceLogRepository {
  final MockDataStore _store;

  MockDeviceLogRepository({MockDataStore? store}) : _store = store ?? MockDataStore();

  @override
  Future<List<DeviceLog>> getLogsForDevice(
    String deviceId, {
    int? limit,
    DateTime? after,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getLogsForDevice(deviceId, limit: limit, after: after);
  }

  @override
  Future<List<DeviceLog>> getLogsForWearer(String wearerId, {int? limit}) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getLogsForWearer(wearerId, limit: limit);
  }

  @override
  Stream<List<DeviceLog>> watchLogsForDevice(String deviceId, {int? limit}) {
    // Simple polling-based implementation for mock
    return Stream.periodic(const Duration(seconds: 1))
        .asyncMap((_) => getLogsForDevice(deviceId, limit: limit));
  }

  @override
  Future<DeviceLog> logConnected({
    required String deviceId,
    required String wearerId,
    Map<String, dynamic>? metadata,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));

    final log = DeviceLog(
      id: _store.generateId(),
      deviceId: deviceId,
      wearerId: wearerId,
      type: DeviceLogType.connected,
      timestamp: DateTime.now(),
      metadata: metadata,
    );

    _store.addDeviceLog(log);
    return log;
  }

  @override
  Future<DeviceLog> logDisconnected({
    required String deviceId,
    required String wearerId,
    Map<String, dynamic>? metadata,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));

    final log = DeviceLog(
      id: _store.generateId(),
      deviceId: deviceId,
      wearerId: wearerId,
      type: DeviceLogType.disconnected,
      timestamp: DateTime.now(),
      metadata: metadata,
    );

    _store.addDeviceLog(log);
    return log;
  }

  @override
  Future<DeviceLog> logLowBattery({
    required String deviceId,
    required String wearerId,
    required int batteryLevel,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));

    final log = DeviceLog(
      id: _store.generateId(),
      deviceId: deviceId,
      wearerId: wearerId,
      type: DeviceLogType.batteryLow,
      timestamp: DateTime.now(),
      metadata: {'batteryLevel': batteryLevel},
    );

    _store.addDeviceLog(log);
    return log;
  }

  @override
  Future<void> clearLogsForDevice(String deviceId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _store.clearLogsForDevice(deviceId);
  }
}
