import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/event_status.dart';
import '../../../domain/models/fall_event.dart';
import '../../../domain/repositories/event_repository.dart';

class FirestoreEventRepository implements EventRepository {
  static const _collection = 'events';

  final FirebaseFirestore _firestore;

  FirestoreEventRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(_collection);

  @override
  Future<FallEvent?> getEvent(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return _fromDoc(doc);
  }

  @override
  Future<List<FallEvent>> getEventsForWearer(
    String wearerId, {
    int? limit,
    DateTime? after,
  }) async {
    Query<Map<String, dynamic>> query = _col
        .where('wearerId', isEqualTo: wearerId)
        .orderBy('timestamp', descending: true);

    if (after != null) {
      query = query.where('timestamp',
          isGreaterThan: after.toIso8601String());
    }
    if (limit != null) {
      query = query.limit(limit);
    }

    final snap = await query.get();
    return snap.docs.map(_fromDoc).toList();
  }

  @override
  Future<List<FallEvent>> getNewEventsForWearer(String wearerId) async {
    final snap = await _col
        .where('wearerId', isEqualTo: wearerId)
        .where('status', isEqualTo: EventStatus.newEvent.toJson())
        .get();
    return snap.docs.map(_fromDoc).toList();
  }

  @override
  Stream<List<FallEvent>> watchEventsForWearer(
    String wearerId, {
    int? limit,
  }) {
    Query<Map<String, dynamic>> query = _col
        .where('wearerId', isEqualTo: wearerId)
        .orderBy('timestamp', descending: true);

    if (limit != null) query = query.limit(limit);

    return query.snapshots().map(
          (snap) => snap.docs.map(_fromDoc).toList(),
        );
  }

  @override
  Stream<int> watchNewEventsCount(String wearerId) {
    return _col
        .where('wearerId', isEqualTo: wearerId)
        .where('status', isEqualTo: EventStatus.newEvent.toJson())
        .snapshots()
        .map((snap) => snap.size);
  }

  @override
  Future<FallEvent> createEvent({
    required String wearerId,
    required DateTime timestamp,
    required double acceleration,
    double? latitude,
    double? longitude,
  }) async {
    final docRef = _col.doc();
    final event = FallEvent(
      id: docRef.id,
      wearerId: wearerId,
      timestamp: timestamp,
      acceleration: acceleration,
      latitude: latitude,
      longitude: longitude,
      status: EventStatus.newEvent,
    );
    final data = event.toJson()..remove('id');
    await docRef.set(data);
    return event;
  }

  @override
  Future<FallEvent> acknowledgeEvent({
    required String eventId,
    required String caregiverId,
  }) async {
    final now = DateTime.now();
    await _col.doc(eventId).update({
      'status': EventStatus.acknowledged.toJson(),
      'acknowledgedAt': now.toIso8601String(),
      'acknowledgedBy': caregiverId,
    });
    final doc = await _col.doc(eventId).get();
    return _fromDoc(doc);
  }

  @override
  Future<FallEvent> resolveEvent(String eventId) async {
    final now = DateTime.now();
    await _col.doc(eventId).update({
      'status': EventStatus.resolved.toJson(),
      'resolvedAt': now.toIso8601String(),
    });
    final doc = await _col.doc(eventId).get();
    return _fromDoc(doc);
  }

  FallEvent _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return FallEvent.fromJson({'id': doc.id, ...data});
  }
}
