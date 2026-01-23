import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/constants/ble_constants.dart';
import '../models/ble_device_connection.dart';
import '../models/discovered_device.dart';
import 'ble_reconnection_handler.dart';

enum BleCoordinatorStatus {
  idle,
  scanning,
  connecting,
  connected,
  disconnected,
  error,
}

class BleCharacteristicNotification {
  final String characteristicUuid;
  final List<int> value;

  const BleCharacteristicNotification({
    required this.characteristicUuid,
    required this.value,
  });
}

class BleCoordinatorException implements Exception {
  final String message;
  const BleCoordinatorException(this.message);

  @override
  String toString() => 'BleCoordinatorException: $message';
}

class BleDeviceCoordinator {
  BleDeviceCoordinator({
    BleReconnectionHandler? reconnectionHandler,
  }) : _reconnectionHandler = reconnectionHandler ?? BleReconnectionHandler();

  final BleReconnectionHandler _reconnectionHandler;

  // --- Internal state ---
  BluetoothDevice? _connectedDevice;
  BleDeviceConnection? _activeConnection;
  StreamSubscription<BluetoothConnectionState>? _connectionStateSubscription;
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  final Map<String, StreamSubscription<List<int>>> _notificationSubscriptions =
      {};

  // --- Exposed streams ---
  final BehaviorSubject<BleCoordinatorStatus> _statusController =
      BehaviorSubject.seeded(BleCoordinatorStatus.idle);
  final BehaviorSubject<List<DiscoveredDevice>> _discoveredDevicesController =
      BehaviorSubject.seeded([]);
  final BehaviorSubject<BleDeviceConnection?> _connectionController =
      BehaviorSubject.seeded(null);
  final PublishSubject<BleCharacteristicNotification> _notificationController =
      PublishSubject();

  // --- Public stream getters ---
  Stream<BleCoordinatorStatus> get statusStream => _statusController.stream;
  Stream<List<DiscoveredDevice>> get discoveredDevicesStream =>
      _discoveredDevicesController.stream;
  Stream<BleDeviceConnection?> get connectionStream =>
      _connectionController.stream;
  Stream<BleCharacteristicNotification> get notificationStream =>
      _notificationController.stream;

  // --- Current values ---
  BleCoordinatorStatus get currentStatus => _statusController.value;
  BleDeviceConnection? get activeConnection => _activeConnection;

  // ========================================
  // PUBLIC API
  // ========================================

  /// Check if Bluetooth adapter is on.
  Future<bool> isBluetoothAvailable() async {
    final adapterState = await FlutterBluePlus.adapterState.first;
    return adapterState == BluetoothAdapterState.on;
  }

  /// Start scanning for FallDetector devices.
  Future<void> startScan() async {
    if (_statusController.value == BleCoordinatorStatus.scanning) return;

    _statusController.add(BleCoordinatorStatus.scanning);
    _discoveredDevicesController.add([]);

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: BleConstants.scanTimeoutSeconds),
      androidUsesFineLocation: false,
    );

    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      final fallDetectorDevices = results
          .where((r) => r.advertisementData.advName
              .startsWith(BleConstants.deviceNamePrefix))
          .map((r) => DiscoveredDevice.fromScanResult(r))
          .toList();

      _discoveredDevicesController.add(fallDetectorDevices);
    });

    // Listen for scan completion
    FlutterBluePlus.isScanning.where((scanning) => !scanning).first.then((_) {
      if (_statusController.value == BleCoordinatorStatus.scanning) {
        _statusController.add(BleCoordinatorStatus.idle);
      }
    });
  }

  /// Stop an active scan.
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    if (_statusController.value == BleCoordinatorStatus.scanning) {
      _statusController.add(BleCoordinatorStatus.idle);
    }
  }

  /// Connect to a discovered device, discover services, and build
  /// the characteristic map.
  Future<void> connectToDevice(DiscoveredDevice device) async {
    await stopScan();
    _statusController.add(BleCoordinatorStatus.connecting);

    try {
      await device.device.connect(
        timeout:
            const Duration(seconds: BleConstants.connectionTimeoutSeconds),
        autoConnect: false,
      );

      _connectedDevice = device.device;
      _listenToConnectionState(device.device);

      final services = await device.device.discoverServices();
      final characteristicMap = _buildCharacteristicMap(services);

      _activeConnection = BleDeviceConnection(
        device: device.device,
        services: services,
        characteristicsByUuid: characteristicMap,
      );

      _connectionController.add(_activeConnection);
      _statusController.add(BleCoordinatorStatus.connected);
      _reconnectionHandler.reset();
    } catch (e) {
      _statusController.add(BleCoordinatorStatus.error);
      rethrow;
    }
  }

  /// Disconnect from the current device.
  Future<void> disconnect() async {
    _reconnectionHandler.cancel();
    await _cancelAllNotifications();
    await _connectionStateSubscription?.cancel();

    if (_connectedDevice != null) {
      await _connectedDevice!.disconnect();
    }

    _connectedDevice = null;
    _activeConnection = null;
    _connectionController.add(null);
    _statusController.add(BleCoordinatorStatus.disconnected);
  }

  /// Read a characteristic value by UUID.
  Future<List<int>> readCharacteristic(String characteristicUuid) async {
    final characteristic =
        _activeConnection?.getCharacteristic(characteristicUuid);
    if (characteristic == null) {
      throw BleCoordinatorException(
        'Characteristic $characteristicUuid not found',
      );
    }
    return await characteristic.read();
  }

  /// Write data to a characteristic by UUID.
  Future<void> writeCharacteristic(
    String characteristicUuid,
    List<int> data, {
    bool withoutResponse = false,
  }) async {
    final characteristic =
        _activeConnection?.getCharacteristic(characteristicUuid);
    if (characteristic == null) {
      throw BleCoordinatorException(
        'Characteristic $characteristicUuid not found',
      );
    }
    await characteristic.write(data, withoutResponse: withoutResponse);
  }

  /// Subscribe to notifications on a characteristic.
  /// Values are emitted on [notificationStream].
  Future<void> subscribeToCharacteristic(String characteristicUuid) async {
    final characteristic =
        _activeConnection?.getCharacteristic(characteristicUuid);
    if (characteristic == null) {
      throw BleCoordinatorException(
        'Characteristic $characteristicUuid not found',
      );
    }

    await characteristic.setNotifyValue(true);

    _notificationSubscriptions[characteristicUuid] =
        characteristic.onValueReceived.listen((value) {
      _notificationController.add(BleCharacteristicNotification(
        characteristicUuid: characteristicUuid,
        value: value,
      ));
    });
  }

  /// Unsubscribe from notifications on a characteristic.
  Future<void> unsubscribeFromCharacteristic(String characteristicUuid) async {
    final characteristic =
        _activeConnection?.getCharacteristic(characteristicUuid);
    if (characteristic != null) {
      await characteristic.setNotifyValue(false);
    }
    await _notificationSubscriptions[characteristicUuid]?.cancel();
    _notificationSubscriptions.remove(characteristicUuid);
  }

  /// Clean up all resources.
  Future<void> dispose() async {
    await disconnect();
    await _statusController.close();
    await _discoveredDevicesController.close();
    await _connectionController.close();
    await _notificationController.close();
  }

  // ========================================
  // PRIVATE METHODS
  // ========================================

  void _listenToConnectionState(BluetoothDevice device) {
    _connectionStateSubscription?.cancel();
    _connectionStateSubscription = device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        _handleUnexpectedDisconnection();
      }
    });
  }

  void _handleUnexpectedDisconnection() {
    _activeConnection = null;
    _connectionController.add(null);
    _cancelAllNotifications();

    if (_connectedDevice != null) {
      _statusController.add(BleCoordinatorStatus.connecting);
      _reconnectionHandler.attemptReconnection(
        device: _connectedDevice!,
        onReconnected: (device) async {
          final services = await device.discoverServices();
          final characteristicMap = _buildCharacteristicMap(services);

          _activeConnection = BleDeviceConnection(
            device: device,
            services: services,
            characteristicsByUuid: characteristicMap,
          );

          _connectionController.add(_activeConnection);
          _statusController.add(BleCoordinatorStatus.connected);
          _listenToConnectionState(device);
        },
        onFailed: () {
          _connectedDevice = null;
          _statusController.add(BleCoordinatorStatus.disconnected);
        },
      );
    }
  }

  Map<String, BluetoothCharacteristic> _buildCharacteristicMap(
    List<BluetoothService> services,
  ) {
    final map = <String, BluetoothCharacteristic>{};
    for (final service in services) {
      for (final characteristic in service.characteristics) {
        map[characteristic.uuid.str.toLowerCase()] = characteristic;
      }
    }
    return map;
  }

  Future<void> _cancelAllNotifications() async {
    for (final sub in _notificationSubscriptions.values) {
      await sub.cancel();
    }
    _notificationSubscriptions.clear();
  }
}
