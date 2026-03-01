import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import 'mock_data_store.dart';

class MockUserRepository implements UserRepository {
  final MockDataStore _store;

  MockUserRepository({MockDataStore? store}) : _store = store ?? MockDataStore();

  @override
  Future<Wearer?> getWearer(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getWearer(id);
  }

  @override
  Future<Caregiver?> getCaregiver(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getCaregiver(id);
  }

  @override
  Stream<Wearer?> watchWearer(String id) {
    return _store.watchWearer(id);
  }

  @override
  Stream<Caregiver?> watchCaregiver(String id) {
    return _store.watchCaregiver(id);
  }

  @override
  Future<Wearer> createWearer({
    required String userId,
    required String email,
    required String name,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final wearer = Wearer(
      user: User(
        id: userId,
        email: email,
        name: name,
        role: UserRole.wearer,
        createdAt: DateTime.now(),
      ),
    );

    _store.setWearer(wearer);
    return wearer;
  }

  @override
  Future<Caregiver> createCaregiver({
    required String userId,
    required String email,
    required String name,
    required String wearerId,
    required String relationship,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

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

    _store.setCaregiver(caregiver);
    return caregiver;
  }

  @override
  Future<Wearer> updateWearer(Wearer wearer) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _store.setWearer(wearer);
    return wearer;
  }

  @override
  Future<Caregiver> updateCaregiver(Caregiver caregiver) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _store.setCaregiver(caregiver);
    return caregiver;
  }

  @override
  Future<void> linkWearerAndCaregiver({
    required String wearerId,
    required String caregiverId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final wearer = _store.getWearer(wearerId);
    final caregiver = _store.getCaregiver(caregiverId);

    if (wearer != null) {
      _store.setWearer(wearer.copyWith(caregiverId: caregiverId));
    }
    if (caregiver != null) {
      _store.setCaregiver(caregiver.copyWith(wearerId: wearerId));
    }
  }

  @override
  Future<void> unlinkWearerAndCaregiver({
    required String wearerId,
    required String caregiverId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final wearer = _store.getWearer(wearerId);
    final caregiver = _store.getCaregiver(caregiverId);

    if (wearer != null) {
      _store.setWearer(wearer.copyWith(clearCaregiverId: true));
    }
    if (caregiver != null) {
      _store.setCaregiver(caregiver.copyWith(clearWearerId: true));
    }
  }
}
