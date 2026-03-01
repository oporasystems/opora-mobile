import 'dart:async';

import 'package:rxdart/rxdart.dart';

import '../../../domain/models/models.dart';

/// In-memory data store for mock repositories.
/// Simulates Firestore with reactive streams.
class MockDataStore {
  static final MockDataStore _instance = MockDataStore._internal();
  factory MockDataStore() => _instance;
  MockDataStore._internal();

  // Current authenticated user
  final BehaviorSubject<User?> _currentUser = BehaviorSubject.seeded(null);
  Stream<User?> get authStateChanges => _currentUser.stream;
  User? get currentUser => _currentUser.value;
  set currentUser(User? user) => _currentUser.add(user);

  // Users (wearers and caregivers)
  final Map<String, Wearer> _wearers = {};
  final Map<String, Caregiver> _caregivers = {};
  final Map<String, BehaviorSubject<Wearer?>> _wearerStreams = {};
  final Map<String, BehaviorSubject<Caregiver?>> _caregiverStreams = {};

  // Devices
  final Map<String, Device> _devices = {};
  final Map<String, BehaviorSubject<Device?>> _deviceStreams = {};

  // Connections
  final Map<String, Connection> _connections = {};
  final Map<String, BehaviorSubject<Connection?>> _connectionStreams = {};

  // Events
  final Map<String, FallEvent> _events = {};
  final Map<String, BehaviorSubject<List<FallEvent>>> _eventStreams = {};

  // Device logs
  final Map<String, DeviceLog> _deviceLogs = {};

  // ID generators
  int _idCounter = 0;
  String generateId() => 'mock_${++_idCounter}_${DateTime.now().millisecondsSinceEpoch}';

  // ============ Wearer Operations ============

  Wearer? getWearer(String id) => _wearers[id];

  Stream<Wearer?> watchWearer(String id) {
    _wearerStreams[id] ??= BehaviorSubject.seeded(_wearers[id]);
    return _wearerStreams[id]!.stream;
  }

  void setWearer(Wearer wearer) {
    _wearers[wearer.id] = wearer;
    _wearerStreams[wearer.id]?.add(wearer);
  }

  // ============ Caregiver Operations ============

  Caregiver? getCaregiver(String id) => _caregivers[id];

  Stream<Caregiver?> watchCaregiver(String id) {
    _caregiverStreams[id] ??= BehaviorSubject.seeded(_caregivers[id]);
    return _caregiverStreams[id]!.stream;
  }

  void setCaregiver(Caregiver caregiver) {
    _caregivers[caregiver.id] = caregiver;
    _caregiverStreams[caregiver.id]?.add(caregiver);
  }

  // ============ Device Operations ============

  Device? getDevice(String id) => _devices[id];

  Device? getDeviceForWearer(String wearerId) {
    return _devices.values.where((d) => d.wearerId == wearerId).firstOrNull;
  }

  Stream<Device?> watchDevice(String id) {
    _deviceStreams[id] ??= BehaviorSubject.seeded(_devices[id]);
    return _deviceStreams[id]!.stream;
  }

  Stream<Device?> watchDeviceForWearer(String wearerId) {
    return Stream.periodic(const Duration(milliseconds: 500))
        .map((_) => getDeviceForWearer(wearerId))
        .distinct();
  }

  void setDevice(Device device) {
    _devices[device.id] = device;
    _deviceStreams[device.id]?.add(device);
  }

  void removeDevice(String id) {
    _devices.remove(id);
    _deviceStreams[id]?.add(null);
  }

  // ============ Connection Operations ============

  Connection? getConnection(String id) => _connections[id];

  Connection? getConnectionByInviteCode(String inviteCode) {
    return _connections.values.where((c) => c.inviteCode == inviteCode).firstOrNull;
  }

  Connection? getActiveConnectionForWearer(String wearerId) {
    return _connections.values
        .where((c) => c.wearerId == wearerId && c.status == ConnectionStatus.active)
        .firstOrNull;
  }

  Connection? getActiveConnectionForCaregiver(String caregiverId) {
    return _connections.values
        .where((c) => c.caregiverId == caregiverId && c.status == ConnectionStatus.active)
        .firstOrNull;
  }

  Stream<Connection?> watchConnectionForWearer(String wearerId) {
    final key = 'wearer_$wearerId';
    _connectionStreams[key] ??= BehaviorSubject.seeded(getActiveConnectionForWearer(wearerId));
    return _connectionStreams[key]!.stream;
  }

  Stream<Connection?> watchConnectionForCaregiver(String caregiverId) {
    final key = 'caregiver_$caregiverId';
    _connectionStreams[key] ??= BehaviorSubject.seeded(getActiveConnectionForCaregiver(caregiverId));
    return _connectionStreams[key]!.stream;
  }

  void setConnection(Connection connection) {
    _connections[connection.id] = connection;
    _connectionStreams['wearer_${connection.wearerId}']?.add(
      connection.status == ConnectionStatus.active ? connection : null,
    );
    if (connection.caregiverId != null) {
      _connectionStreams['caregiver_${connection.caregiverId}']?.add(
        connection.status == ConnectionStatus.active ? connection : null,
      );
    }
  }

  // ============ Event Operations ============

  FallEvent? getEvent(String id) => _events[id];

  List<FallEvent> getEventsForWearer(String wearerId, {int? limit, DateTime? after}) {
    var events = _events.values
        .where((e) => e.wearerId == wearerId)
        .where((e) => after == null || e.timestamp.isAfter(after))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (limit != null) {
      events = events.take(limit).toList();
    }
    return events;
  }

  List<FallEvent> getNewEventsForWearer(String wearerId) {
    return _events.values
        .where((e) => e.wearerId == wearerId && e.status == EventStatus.newEvent)
        .toList();
  }

  Stream<List<FallEvent>> watchEventsForWearer(String wearerId, {int? limit}) {
    final key = 'events_$wearerId';
    _eventStreams[key] ??= BehaviorSubject.seeded(getEventsForWearer(wearerId, limit: limit));
    return _eventStreams[key]!.stream;
  }

  void setEvent(FallEvent event) {
    _events[event.id] = event;
    _notifyEventStreams(event.wearerId);
  }

  void _notifyEventStreams(String wearerId) {
    final key = 'events_$wearerId';
    _eventStreams[key]?.add(getEventsForWearer(wearerId));
  }

  // ============ Device Log Operations ============

  List<DeviceLog> getLogsForDevice(String deviceId, {int? limit, DateTime? after}) {
    var logs = _deviceLogs.values
        .where((l) => l.deviceId == deviceId)
        .where((l) => after == null || l.timestamp.isAfter(after))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (limit != null) {
      logs = logs.take(limit).toList();
    }
    return logs;
  }

  List<DeviceLog> getLogsForWearer(String wearerId, {int? limit}) {
    var logs = _deviceLogs.values
        .where((l) => l.wearerId == wearerId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (limit != null) {
      logs = logs.take(limit).toList();
    }
    return logs;
  }

  void addDeviceLog(DeviceLog log) {
    _deviceLogs[log.id] = log;
  }

  void clearLogsForDevice(String deviceId) {
    _deviceLogs.removeWhere((_, log) => log.deviceId == deviceId);
  }

  // ============ Debug Operations ============

  void clearAllData() {
    _currentUser.add(null);
    _wearers.clear();
    _caregivers.clear();
    _devices.clear();
    _connections.clear();
    _events.clear();
    _deviceLogs.clear();
    _idCounter = 0;
  }

  /// Seed demo data for testing
  void seedDemoData() {
    final now = DateTime.now();

    // Create demo wearer
    final wearerUser = User(
      id: 'wearer_demo',
      email: 'wearer@demo.com',
      name: 'Maria Petrenko',
      role: UserRole.wearer,
      createdAt: now.subtract(const Duration(days: 30)),
    );

    final wearer = Wearer(
      user: wearerUser,
      age: 78,
      address: 'Kyiv, Ukraine',
      medicalNotes: 'Heart condition, uses walker',
      deviceId: 'device_demo',
      caregiverId: 'caregiver_demo',
    );
    setWearer(wearer);

    // Create demo caregiver
    final caregiverUser = User(
      id: 'caregiver_demo',
      email: 'caregiver@demo.com',
      name: 'Olena Petrenko',
      role: UserRole.caregiver,
      createdAt: now.subtract(const Duration(days: 25)),
    );

    final caregiver = Caregiver(
      user: caregiverUser,
      wearerId: 'wearer_demo',
      relationship: 'Daughter',
    );
    setCaregiver(caregiver);

    // Create demo device
    final device = Device(
      id: 'device_demo',
      name: 'FallDetector-48',
      batteryLevel: 78,
      firmwareVersion: '1.2.3',
      lastSeen: now.subtract(const Duration(minutes: 2)),
      pairedAt: now.subtract(const Duration(days: 20)),
      wearerId: 'wearer_demo',
    );
    setDevice(device);

    // Create demo connection
    final connection = Connection(
      id: 'connection_demo',
      wearerId: 'wearer_demo',
      caregiverId: 'caregiver_demo',
      status: ConnectionStatus.active,
      inviteCode: 'DEMO123',
      createdAt: now.subtract(const Duration(days: 25)),
      activatedAt: now.subtract(const Duration(days: 25)),
    );
    setConnection(connection);

    // Create some demo events
    final event1 = FallEvent(
      id: 'event_1',
      wearerId: 'wearer_demo',
      timestamp: now.subtract(const Duration(days: 5)),
      acceleration: 2.45,
      latitude: 50.4501,
      longitude: 30.5234,
      status: EventStatus.resolved,
      acknowledgedAt: now.subtract(const Duration(days: 5)),
      resolvedAt: now.subtract(const Duration(days: 5)),
      acknowledgedBy: 'caregiver_demo',
    );
    setEvent(event1);

    final event2 = FallEvent(
      id: 'event_2',
      wearerId: 'wearer_demo',
      timestamp: now.subtract(const Duration(hours: 3)),
      acceleration: 1.89,
      latitude: 50.4501,
      longitude: 30.5234,
      status: EventStatus.acknowledged,
      acknowledgedAt: now.subtract(const Duration(hours: 2)),
      acknowledgedBy: 'caregiver_demo',
    );
    setEvent(event2);

    // Set current user as wearer for demo
    currentUser = wearerUser;
  }
}
