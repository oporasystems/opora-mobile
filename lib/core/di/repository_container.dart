import '../../data/repositories/firebase/firebase_auth_repository.dart';
import '../../data/repositories/firebase/firestore_connection_repository.dart';
import '../../data/repositories/firebase/firestore_device_log_repository.dart';
import '../../data/repositories/firebase/firestore_device_repository.dart';
import '../../data/repositories/firebase/firestore_event_repository.dart';
import '../../data/repositories/firebase/firestore_user_repository.dart';
import '../../data/repositories/mock/mock_repositories.dart';
import '../../domain/repositories/repositories.dart';
import 'data_source_mode.dart';

/// Container that creates and holds all repository instances.
///
/// Repositories are created lazily but cached for the lifetime of the container.
/// To switch implementations, create a new container instance.
class RepositoryContainer {
  final DataSourceMode mode;
  final MockDataStore? _mockDataStore;

  RepositoryContainer({
    required this.mode,
    MockDataStore? mockDataStore,
  }) : _mockDataStore =
            mockDataStore ?? (mode == DataSourceMode.mock ? MockDataStore() : null);

  // Cached instances
  AuthRepository? _authRepository;
  UserRepository? _userRepository;
  DeviceRepository? _deviceRepository;
  ConnectionRepository? _connectionRepository;
  EventRepository? _eventRepository;
  DeviceLogRepository? _deviceLogRepository;

  AuthRepository get authRepository {
    return _authRepository ??= _createAuthRepository();
  }

  UserRepository get userRepository {
    return _userRepository ??= _createUserRepository();
  }

  DeviceRepository get deviceRepository {
    return _deviceRepository ??= _createDeviceRepository();
  }

  ConnectionRepository get connectionRepository {
    return _connectionRepository ??= _createConnectionRepository();
  }

  EventRepository get eventRepository {
    return _eventRepository ??= _createEventRepository();
  }

  DeviceLogRepository get deviceLogRepository {
    return _deviceLogRepository ??= _createDeviceLogRepository();
  }

  /// Get the mock data store (for debug operations like reset).
  /// Returns null if not in mock mode.
  MockDataStore? get mockDataStore => _mockDataStore;

  // Factory methods for each repository
  AuthRepository _createAuthRepository() {
    switch (mode) {
      case DataSourceMode.mock:
        return MockAuthRepository(store: _mockDataStore);
      case DataSourceMode.real:
        return FirebaseAuthRepository();
    }
  }

  UserRepository _createUserRepository() {
    switch (mode) {
      case DataSourceMode.mock:
        return MockUserRepository(store: _mockDataStore);
      case DataSourceMode.real:
        return FirestoreUserRepository();
    }
  }

  DeviceRepository _createDeviceRepository() {
    switch (mode) {
      case DataSourceMode.mock:
        return MockDeviceRepository(store: _mockDataStore);
      case DataSourceMode.real:
        return FirestoreDeviceRepository();
    }
  }

  ConnectionRepository _createConnectionRepository() {
    switch (mode) {
      case DataSourceMode.mock:
        return MockConnectionRepository(store: _mockDataStore);
      case DataSourceMode.real:
        return FirestoreConnectionRepository();
    }
  }

  EventRepository _createEventRepository() {
    switch (mode) {
      case DataSourceMode.mock:
        return MockEventRepository(store: _mockDataStore);
      case DataSourceMode.real:
        return FirestoreEventRepository();
    }
  }

  DeviceLogRepository _createDeviceLogRepository() {
    switch (mode) {
      case DataSourceMode.mock:
        return MockDeviceLogRepository(store: _mockDataStore);
      case DataSourceMode.real:
        return FirestoreDeviceLogRepository();
    }
  }

  /// Seed demo data (only works in mock mode).
  void seedDemoData() {
    _mockDataStore?.seedDemoData();
  }

  /// Clear all data (only works in mock mode).
  void clearAllData() {
    _mockDataStore?.clearAllData();
  }
}
