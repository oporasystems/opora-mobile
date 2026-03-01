import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/models.dart';
import '../../../domain/repositories/user_repository.dart';

class FirestoreUserRepository implements UserRepository {
  final FirebaseFirestore _firestore;

  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ---------------------------------------------------------------------------
  // Wearer
  // ---------------------------------------------------------------------------

  @override
  Future<Wearer?> getWearer(String id) async {
    final doc = await _firestore.collection('users').doc(id).get();
    if (!doc.exists) return null;
    return Wearer.fromJson({'id': doc.id, ...doc.data()!});
  }

  @override
  Stream<Wearer?> watchWearer(String id) {
    return _firestore.collection('users').doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Wearer.fromJson({'id': doc.id, ...doc.data()!});
    });
  }

  @override
  Future<Wearer> createWearer({
    required String userId,
    required String email,
    required String name,
  }) async {
    final wearer = Wearer(
      user: User(
        id: userId,
        email: email,
        name: name,
        role: UserRole.wearer,
        createdAt: DateTime.now(),
      ),
    );

    await _firestore
        .collection('users')
        .doc(userId)
        .set(wearer.toJson(), SetOptions(merge: true));

    return wearer;
  }

  @override
  Future<Wearer> updateWearer(Wearer wearer) async {
    await _firestore
        .collection('users')
        .doc(wearer.id)
        .update(wearer.toJson());
    return wearer;
  }

  // ---------------------------------------------------------------------------
  // Caregiver
  // ---------------------------------------------------------------------------

  @override
  Future<Caregiver?> getCaregiver(String id) async {
    final doc = await _firestore.collection('users').doc(id).get();
    if (!doc.exists) return null;
    return Caregiver.fromJson({'id': doc.id, ...doc.data()!});
  }

  @override
  Stream<Caregiver?> watchCaregiver(String id) {
    return _firestore.collection('users').doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Caregiver.fromJson({'id': doc.id, ...doc.data()!});
    });
  }

  @override
  Future<Caregiver> createCaregiver({
    required String userId,
    required String email,
    required String name,
    required String wearerId,
    required String relationship,
  }) async {
    final caregiver = Caregiver(
      user: User(
        id: userId,
        email: email,
        name: name,
        role: UserRole.caregiver,
        createdAt: DateTime.now(),
      ),
      wearerId: wearerId,
      relationship: relationship,
    );

    await _firestore
        .collection('users')
        .doc(userId)
        .set(caregiver.toJson(), SetOptions(merge: true));

    return caregiver;
  }

  @override
  Future<Caregiver> updateCaregiver(Caregiver caregiver) async {
    await _firestore
        .collection('users')
        .doc(caregiver.id)
        .update(caregiver.toJson());
    return caregiver;
  }

  // ---------------------------------------------------------------------------
  // Relations
  // ---------------------------------------------------------------------------

  @override
  Future<void> linkWearerAndCaregiver({
    required String wearerId,
    required String caregiverId,
  }) async {
    final batch = _firestore.batch();

    batch.update(
      _firestore.collection('users').doc(wearerId),
      {'caregiverId': caregiverId},
    );
    batch.update(
      _firestore.collection('users').doc(caregiverId),
      {'wearerId': wearerId},
    );

    await batch.commit();
  }

  @override
  Future<void> unlinkWearerAndCaregiver({
    required String wearerId,
    required String caregiverId,
  }) async {
    final batch = _firestore.batch();

    batch.update(
      _firestore.collection('users').doc(wearerId),
      {'caregiverId': FieldValue.delete()},
    );
    batch.update(
      _firestore.collection('users').doc(caregiverId),
      {'wearerId': FieldValue.delete()},
    );

    await batch.commit();
  }
}
