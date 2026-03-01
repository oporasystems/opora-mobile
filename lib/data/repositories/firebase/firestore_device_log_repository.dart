import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/device_log.dart';
import '../../../domain/models/device_log_type.dart';
import '../../../domain/repositories/device_log_repository.dart';

class FirestoreDeviceLogRepository implements DeviceLogRepository {
  static const _collection = 'device_logs';

  final FirebaseFirestore _firestore;

  FirestoreDeviceLogRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(_collection);

  @override
  Future<List<DeviceLog>> getLogsForDevice(
    String deviceId, {
    int? limit,
    DateTime? after,
  }) async {
    Query<Map<String, dynamic>> query = _col
        .where('deviceId', isEqualTo: deviceId)
        .orderBy('timestamp', descending: true);

    if (after != null) {
      query = query.where('timestamp',
          isGreaterThan: after.toIso8601String());
    }
    if (limit != null) query = query.limit(limit);

    final snap = await query.get();
    return snap.docs.map(_fromDoc).toList();
  }

  @override
  Future<List<DeviceLog>> getLogsForWearer(
    String wearerId, {
    int? limit,
  }) async {
    Query<Map<String, dynamic>> query = _col
        .where('wearerId', isEqualTo: wearerId)
        .orderBy('timestamp', descending: true);

    if (limit != null) query = query.limit(limit);

    final snap = await query.get();
    return snap.docs.map(_fromDoc).toList();
  }

  @override
  Stream<List<DeviceLog>> watchLogsForDevice(
    String deviceId, {
    int? limit,
  }) {
    Query<Map<String, dynamic>> query = _col
        .where('deviceId', isEqualTo: deviceId)
        .orderBy('timestamp', descending: true);

    if (limit != null) query = query.limit(limit);

    return query.snapshots().map(
          (snap) => snap.docs.map(_fromDoc).toList(),
        );
  }

  @override
  Future<DeviceLog> logConnected({
    required String deviceId,
    required String wearerId,
    Map<String, dynamic>? metadata,
  }) =>
      _addLog(
        deviceId: deviceId,
        wearerId: wearerId,
        type: DeviceLogType.connected,
        metadata: metadata,
      );

  @override
  Future<DeviceLog> logDisconnected({
    required String deviceId,
    required String wearerId,
    Map<String, dynamic>? metadata,
  }) =>
      _addLog(
        deviceId: deviceId,
        wearerId: wearerId,
        type: DeviceLogType.disconnected,
        metadata: metadata,
      );

  @override
  Future<DeviceLog> logLowBattery({
    required String deviceId,
    required String wearerId,
    required int batteryLevel,
  }) =>
      _addLog(
        deviceId: deviceId,
        wearerId: wearerId,
        type: DeviceLogType.batteryLow,
        metadata: {'batteryLevel': batteryLevel},
      );

  @override
  Future<void> clearLogsForDevice(String deviceId) async {
    final snap =
        await _col.where('deviceId', isEqualTo: deviceId).get();
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<DeviceLog> _addLog({
    required String deviceId,
    required String wearerId,
    required DeviceLogType type,
    Map<String, dynamic>? metadata,
  }) async {
    final docRef = _col.doc();
    final now = DateTime.now();
    final log = DeviceLog(
      id: docRef.id,
      deviceId: deviceId,
      wearerId: wearerId,
      type: type,
      timestamp: now,
      metadata: metadata,
    );
    final data = log.toJson()..remove('id');
    await docRef.set(data);
    return log;
  }

  DeviceLog _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return DeviceLog.fromJson({'id': doc.id, ...data});
  }
}
