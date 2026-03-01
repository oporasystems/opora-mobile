import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import 'mock_data_store.dart';

class MockAuthRepository implements AuthRepository {
  final MockDataStore _store;

  MockAuthRepository({MockDataStore? store}) : _store = store ?? MockDataStore();

  @override
  Future<User?> getCurrentUser() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.currentUser;
  }

  @override
  Stream<User?> get authStateChanges => _store.authStateChanges;

  @override
  Future<User> signInWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Check if user exists, otherwise create new one
    final existingWearer = _store.getWearer('google_user_1');
    if (existingWearer != null) {
      _store.currentUser = existingWearer.user;
      return existingWearer.user;
    }

    // For demo, create a new wearer
    final user = User(
      id: _store.generateId(),
      email: 'user@gmail.com',
      name: 'Demo User',
      role: UserRole.wearer,
      createdAt: DateTime.now(),
    );

    _store.currentUser = user;
    return user;
  }

  @override
  Future<User> signInWithApple() async {
    await Future.delayed(const Duration(milliseconds: 500));

    final user = User(
      id: _store.generateId(),
      email: 'user@icloud.com',
      name: 'Apple User',
      role: UserRole.wearer,
      createdAt: DateTime.now(),
    );

    _store.currentUser = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _store.currentUser = null;
  }

  @override
  Future<void> updateFcmToken(String token) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final user = _store.currentUser;
    if (user != null) {
      _store.currentUser = user.copyWith(fcmToken: token);
    }
  }

  @override
  Future<void> deleteAccount() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _store.clearAllData();
  }
}
