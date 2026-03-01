import '../models/models.dart';

/// Device log repository interface for tracking device connection history.
abstract class DeviceLogRepository {
  /// Get logs for device (ordered by timestamp desc).
  Future<List<DeviceLog>> getLogsForDevice(
    String deviceId, {
    int? limit,
    DateTime? after,
  });

  /// Get logs for wearer (ordered by timestamp desc).
  Future<List<DeviceLog>> getLogsForWearer(
    String wearerId, {
    int? limit,
  });

  /// Stream logs for device.
  Stream<List<DeviceLog>> watchLogsForDevice(
    String deviceId, {
    int? limit,
  });

  /// Create a connection log entry.
  Future<DeviceLog> logConnected({
    required String deviceId,
    required String wearerId,
    Map<String, dynamic>? metadata,
  });

  /// Create a disconnection log entry.
  Future<DeviceLog> logDisconnected({
    required String deviceId,
    required String wearerId,
    Map<String, dynamic>? metadata,
  });

  /// Create a low battery log entry.
  Future<DeviceLog> logLowBattery({
    required String deviceId,
    required String wearerId,
    required int batteryLevel,
  });

  /// Clear all logs for device (used in debug menu).
  Future<void> clearLogsForDevice(String deviceId);
}
