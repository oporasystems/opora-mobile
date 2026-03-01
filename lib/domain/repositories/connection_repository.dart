import '../models/models.dart';

/// Connection repository interface for managing wearer-caregiver connections.
abstract class ConnectionRepository {
  /// Get connection by ID.
  Future<Connection?> getConnection(String id);

  /// Get connection by invite code.
  Future<Connection?> getConnectionByInviteCode(String inviteCode);

  /// Get active connection for wearer.
  Future<Connection?> getActiveConnectionForWearer(String wearerId);

  /// Get active connection for caregiver.
  Future<Connection?> getActiveConnectionForCaregiver(String caregiverId);

  /// Stream connection for wearer.
  Stream<Connection?> watchConnectionForWearer(String wearerId);

  /// Stream connection for caregiver.
  Stream<Connection?> watchConnectionForCaregiver(String caregiverId);

  /// Create a pending connection (generates invite code).
  Future<Connection> createPendingConnection({
    required String wearerId,
  });

  /// Activate connection (when caregiver accepts invite).
  Future<Connection> activateConnection({
    required String connectionId,
    required String caregiverId,
  });

  /// Revoke connection.
  Future<void> revokeConnection(String connectionId);

  /// Generate invite link from connection.
  String generateInviteLink(Connection connection);

  /// Parse invite code from link.
  String? parseInviteCode(String link);
}
