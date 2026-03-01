import '../models/models.dart';

/// Authentication repository interface.
abstract class AuthRepository {
  /// Get current authenticated user, null if not authenticated.
  Future<User?> getCurrentUser();

  /// Stream of auth state changes.
  Stream<User?> get authStateChanges;

  /// Sign in with Google.
  Future<User> signInWithGoogle();

  /// Sign in with Apple.
  Future<User> signInWithApple();

  /// Sign out current user.
  Future<void> signOut();

  /// Update FCM token for push notifications.
  Future<void> updateFcmToken(String token);

  /// Delete current user account and all associated data.
  Future<void> deleteAccount();
}
