import '../models/models.dart';

/// User repository interface for managing wearer and caregiver data.
abstract class UserRepository {
  /// Get wearer by ID.
  Future<Wearer?> getWearer(String id);

  /// Get caregiver by ID.
  Future<Caregiver?> getCaregiver(String id);

  /// Stream wearer data (for real-time updates).
  Stream<Wearer?> watchWearer(String id);

  /// Stream caregiver data (for real-time updates).
  Stream<Caregiver?> watchCaregiver(String id);

  /// Create a new wearer profile.
  Future<Wearer> createWearer({
    required String userId,
    required String email,
    required String name,
  });

  /// Create a new caregiver profile (after accepting invite).
  Future<Caregiver> createCaregiver({
    required String userId,
    required String email,
    required String name,
    required String wearerId,
    required String relationship,
  });

  /// Update wearer profile.
  Future<Wearer> updateWearer(Wearer wearer);

  /// Update caregiver profile.
  Future<Caregiver> updateCaregiver(Caregiver caregiver);

  /// Link wearer with caregiver (called when connection is activated).
  Future<void> linkWearerAndCaregiver({
    required String wearerId,
    required String caregiverId,
  });

  /// Unlink wearer from caregiver.
  Future<void> unlinkWearerAndCaregiver({
    required String wearerId,
    required String caregiverId,
  });
}
