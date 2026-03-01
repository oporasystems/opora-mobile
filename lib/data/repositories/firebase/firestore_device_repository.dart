import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/device.dart';
import '../../../domain/repositories/device_repository.dart';

class FirestoreDeviceRepository implements DeviceRepository {
  static const _collection = 'devices';

  final FirebaseFirestore _firestore;

  FirestoreDeviceRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(_collection);

  @override
  Future<Device?> getDevice(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return _fromDoc(doc);
  }

  @override
  Future<Device?> getDeviceForWearer(String wearerId) async {
    final snap = await _col
        .where('wearerId', isEqualTo: wearerId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return _fromDoc(snap.docs.first);
  }

  @override
  Stream<Device?> watchDevice(String id) {
    return _col.doc(id).snapshots().map(
          (doc) => doc.exists ? _fromDoc(doc) : null,
        );
  }

  @override
  Stream<Device?> watchDeviceForWearer(String wearerId) {
    return _col
        .where('wearerId', isEqualTo: wearerId)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty ? null : _fromDoc(snap.docs.first));
  }

  @override
  Future<Device> registerDevice({
    required String bleDeviceId,
    required String name,
    required String wearerId,
    int batteryLevel = 100,
    String? firmwareVersion,
  }) async {
    final now = DateTime.now();
    final data = {
      'name': name,
      'batteryLevel': batteryLevel,
      'firmwareVersion': firmwareVersion,
      'lastSeen': now.toIso8601String(),
      'pairedAt': now.toIso8601String(),
      'wearerId': wearerId,
    };
    await _col.doc(bleDeviceId).set(data);
    return Device(
      id: bleDeviceId,
      name: name,
      batteryLevel: batteryLevel,
      firmwareVersion: firmwareVersion,
      lastSeen: now,
      pairedAt: now,
      wearerId: wearerId,
    );
  }

  @override
  Future<Device> updateDevice(Device device) async {
    final data = device.toJson()..remove('id');
    await _col.doc(device.id).update(data);
    return device;
  }

  @override
  Future<void> updateDeviceStatus({
    required String deviceId,
    required int batteryLevel,
  }) async {
    await _col.doc(deviceId).update({
      'batteryLevel': batteryLevel,
      'lastSeen': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> unpairDevice(String deviceId) async {
    await _col.doc(deviceId).delete();
  }

  Device _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Device.fromJson({'id': doc.id, ...data});
  }
}
