import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/connection.dart';
import '../../../domain/models/connection_status.dart';
import '../../../domain/repositories/connection_repository.dart';

class FirestoreConnectionRepository implements ConnectionRepository {
  static const _collection = 'connections';
  static const _baseUrl = 'https://fall-device-test.web.app/invite/';

  final FirebaseFirestore _firestore;

  FirestoreConnectionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection(_collection);

  @override
  Future<Connection?> getConnection(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return _fromDoc(doc);
  }

  @override
  Future<Connection?> getConnectionByInviteCode(String inviteCode) async {
    final snap = await _col
        .where('inviteCode', isEqualTo: inviteCode)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return _fromDoc(snap.docs.first);
  }

  @override
  Future<Connection?> getActiveConnectionForWearer(String wearerId) async {
    final snap = await _col
        .where('wearerId', isEqualTo: wearerId)
        .where('status', isEqualTo: ConnectionStatus.active.toJson())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return _fromDoc(snap.docs.first);
  }

  @override
  Future<Connection?> getActiveConnectionForCaregiver(String caregiverId) async {
    final snap = await _col
        .where('caregiverId', isEqualTo: caregiverId)
        .where('status', isEqualTo: ConnectionStatus.active.toJson())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return _fromDoc(snap.docs.first);
  }

  @override
  Stream<Connection?> watchConnectionForWearer(String wearerId) {
    return _col
        .where('wearerId', isEqualTo: wearerId)
        .where('status', isEqualTo: ConnectionStatus.active.toJson())
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty ? null : _fromDoc(snap.docs.first));
  }

  @override
  Stream<Connection?> watchConnectionForCaregiver(String caregiverId) {
    return _col
        .where('caregiverId', isEqualTo: caregiverId)
        .where('status', isEqualTo: ConnectionStatus.active.toJson())
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty ? null : _fromDoc(snap.docs.first));
  }

  @override
  Future<Connection> createPendingConnection({required String wearerId}) async {
    final inviteCode = _generateInviteCode();
    final now = DateTime.now();
    final docRef = _col.doc();
    final data = {
      'wearerId': wearerId,
      'caregiverId': null,
      'status': ConnectionStatus.pending.toJson(),
      'inviteCode': inviteCode,
      'createdAt': now.toIso8601String(),
      'activatedAt': null,
    };
    await docRef.set(data);
    return Connection(
      id: docRef.id,
      wearerId: wearerId,
      status: ConnectionStatus.pending,
      inviteCode: inviteCode,
      createdAt: now,
    );
  }

  @override
  Future<Connection> activateConnection({
    required String connectionId,
    required String caregiverId,
  }) async {
    final now = DateTime.now();
    final docRef = _col.doc(connectionId);
    await _firestore.runTransaction((tx) async {
      tx.update(docRef, {
        'caregiverId': caregiverId,
        'status': ConnectionStatus.active.toJson(),
        'activatedAt': now.toIso8601String(),
      });
    });
    final updated = await docRef.get();
    return _fromDoc(updated);
  }

  @override
  Future<void> revokeConnection(String connectionId) async {
    await _col.doc(connectionId).update({
      'status': ConnectionStatus.revoked.toJson(),
    });
  }

  @override
  String generateInviteLink(Connection connection) {
    return '$_baseUrl${connection.inviteCode}';
  }

  @override
  String? parseInviteCode(String link) {
    if (!link.startsWith(_baseUrl)) return null;
    return link.substring(_baseUrl.length);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Connection _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Connection(
      id: doc.id,
      wearerId: data['wearerId'] as String,
      caregiverId: data['caregiverId'] as String?,
      status: ConnectionStatus.fromJson(data['status'] as String),
      inviteCode: data['inviteCode'] as String,
      createdAt: DateTime.parse(data['createdAt'] as String),
      activatedAt: data['activatedAt'] != null
          ? DateTime.parse(data['activatedAt'] as String)
          : null,
    );
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random.secure();
    return List.generate(8, (_) => chars[random.nextInt(chars.length)]).join();
  }
}
