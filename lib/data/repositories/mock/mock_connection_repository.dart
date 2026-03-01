import 'dart:math';

import '../../../domain/models/models.dart';
import '../../../domain/repositories/repositories.dart';
import 'mock_data_store.dart';

class MockConnectionRepository implements ConnectionRepository {
  final MockDataStore _store;

  MockConnectionRepository({MockDataStore? store}) : _store = store ?? MockDataStore();

  static const String _inviteLinkBase = 'https://opora.app/invite/';

  @override
  Future<Connection?> getConnection(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getConnection(id);
  }

  @override
  Future<Connection?> getConnectionByInviteCode(String inviteCode) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getConnectionByInviteCode(inviteCode);
  }

  @override
  Future<Connection?> getActiveConnectionForWearer(String wearerId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getActiveConnectionForWearer(wearerId);
  }

  @override
  Future<Connection?> getActiveConnectionForCaregiver(String caregiverId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.getActiveConnectionForCaregiver(caregiverId);
  }

  @override
  Stream<Connection?> watchConnectionForWearer(String wearerId) {
    return _store.watchConnectionForWearer(wearerId);
  }

  @override
  Stream<Connection?> watchConnectionForCaregiver(String caregiverId) {
    return _store.watchConnectionForCaregiver(caregiverId);
  }

  @override
  Future<Connection> createPendingConnection({
    required String wearerId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final connection = Connection(
      id: _store.generateId(),
      wearerId: wearerId,
      status: ConnectionStatus.pending,
      inviteCode: _generateInviteCode(),
      createdAt: DateTime.now(),
    );

    _store.setConnection(connection);
    return connection;
  }

  @override
  Future<Connection> activateConnection({
    required String connectionId,
    required String caregiverId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final connection = _store.getConnection(connectionId);
    if (connection == null) {
      throw Exception('Connection not found');
    }

    final activated = connection.copyWith(
      caregiverId: caregiverId,
      status: ConnectionStatus.active,
      activatedAt: DateTime.now(),
    );

    _store.setConnection(activated);
    return activated;
  }

  @override
  Future<void> revokeConnection(String connectionId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final connection = _store.getConnection(connectionId);
    if (connection != null) {
      _store.setConnection(connection.copyWith(
        status: ConnectionStatus.revoked,
      ));
    }
  }

  @override
  String generateInviteLink(Connection connection) {
    return '$_inviteLinkBase${connection.inviteCode}';
  }

  @override
  String? parseInviteCode(String link) {
    if (link.startsWith(_inviteLinkBase)) {
      return link.substring(_inviteLinkBase.length);
    }
    // Also handle just the code
    if (link.length == 8 && !link.contains('/')) {
      return link;
    }
    return null;
  }

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(8, (_) => chars.codeUnitAt(random.nextInt(chars.length))),
    );
  }
}
