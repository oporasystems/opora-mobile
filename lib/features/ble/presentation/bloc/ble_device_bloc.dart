import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/coordinator/ble_device_coordinator.dart';
import '../../data/models/ble_device_connection.dart';
import 'ble_device_event.dart';
import 'ble_device_state.dart';

class BleDeviceBloc extends Bloc<BleDeviceEvent, BleDeviceState> {
  final BleDeviceCoordinator _coordinator;

  StreamSubscription<BleCoordinatorStatus>? _statusSubscription;
  StreamSubscription<List>? _devicesSubscription;
  StreamSubscription<BleDeviceConnection?>? _connectionSubscription;
  StreamSubscription<BleCharacteristicNotification>? _notificationSubscription;

  BleDeviceBloc({required BleDeviceCoordinator coordinator})
      : _coordinator = coordinator,
        super(const BleDeviceState()) {
    on<BleStartScanRequested>(_onStartScan);
    on<BleStopScanRequested>(_onStopScan);
    on<BleConnectToDeviceRequested>(_onConnectToDevice);
    on<BleDisconnectRequested>(_onDisconnect);
    on<BleSubscribeToCharacteristic>(_onSubscribe);
    on<BleWriteCharacteristic>(_onWrite);
    on<BleReadCharacteristic>(_onRead);

    on<BleDevicesUpdated>(_onDevicesUpdated);
    on<BleStatusChanged>(_onStatusChanged);
    on<BleConnectionUpdated>(_onConnectionUpdated);
    on<BleNotificationReceived>(_onNotificationReceived);

    _subscribeToCoordinator();
  }

  void _subscribeToCoordinator() {
    _statusSubscription = _coordinator.statusStream.listen((status) {
      add(BleStatusChanged(status));
    });

    _devicesSubscription =
        _coordinator.discoveredDevicesStream.listen((devices) {
      add(BleDevicesUpdated(devices));
    });

    _connectionSubscription =
        _coordinator.connectionStream.listen((connection) {
      add(BleConnectionUpdated(connection));
    });

    _notificationSubscription =
        _coordinator.notificationStream.listen((notification) {
      add(BleNotificationReceived(notification));
    });
  }

  Future<void> _onStartScan(
    BleStartScanRequested event,
    Emitter<BleDeviceState> emit,
  ) async {
    final available = await _coordinator.isBluetoothAvailable();
    if (!available) {
      emit(state.copyWith(status: BleStatus.bluetoothOff));
      return;
    }
    await _coordinator.startScan();
  }

  Future<void> _onStopScan(
    BleStopScanRequested event,
    Emitter<BleDeviceState> emit,
  ) async {
    await _coordinator.stopScan();
  }

  Future<void> _onConnectToDevice(
    BleConnectToDeviceRequested event,
    Emitter<BleDeviceState> emit,
  ) async {
    try {
      await _coordinator.connectToDevice(event.device);
    } catch (e) {
      emit(state.copyWith(
        status: BleStatus.error,
        errorMessage: 'Failed to connect: $e',
      ));
    }
  }

  Future<void> _onDisconnect(
    BleDisconnectRequested event,
    Emitter<BleDeviceState> emit,
  ) async {
    await _coordinator.disconnect();
  }

  Future<void> _onSubscribe(
    BleSubscribeToCharacteristic event,
    Emitter<BleDeviceState> emit,
  ) async {
    try {
      await _coordinator.subscribeToCharacteristic(event.characteristicUuid);
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Subscribe failed: $e'));
    }
  }

  Future<void> _onWrite(
    BleWriteCharacteristic event,
    Emitter<BleDeviceState> emit,
  ) async {
    try {
      await _coordinator.writeCharacteristic(
          event.characteristicUuid, event.data);
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Write failed: $e'));
    }
  }

  Future<void> _onRead(
    BleReadCharacteristic event,
    Emitter<BleDeviceState> emit,
  ) async {
    try {
      final value =
          await _coordinator.readCharacteristic(event.characteristicUuid);
      final updatedReadValues =
          Map<String, List<int>>.from(state.lastReadValues);
      updatedReadValues[event.characteristicUuid] = value;
      emit(state.copyWith(lastReadValues: updatedReadValues));
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Read failed: $e'));
    }
  }

  void _onDevicesUpdated(
    BleDevicesUpdated event,
    Emitter<BleDeviceState> emit,
  ) {
    emit(state.copyWith(discoveredDevices: event.devices));
  }

  void _onStatusChanged(
    BleStatusChanged event,
    Emitter<BleDeviceState> emit,
  ) {
    final bleStatus = _mapCoordinatorStatus(event.status);
    emit(state.copyWith(status: bleStatus, clearError: true));
  }

  void _onConnectionUpdated(
    BleConnectionUpdated event,
    Emitter<BleDeviceState> emit,
  ) {
    if (event.connection != null) {
      emit(state.copyWith(connection: event.connection));
    } else {
      emit(state.copyWith(clearConnection: true));
    }
  }

  void _onNotificationReceived(
    BleNotificationReceived event,
    Emitter<BleDeviceState> emit,
  ) {
    final updatedNotifications =
        Map<String, List<int>>.from(state.lastNotificationValues);
    updatedNotifications[event.notification.characteristicUuid] =
        event.notification.value;
    emit(state.copyWith(lastNotificationValues: updatedNotifications));
  }

  BleStatus _mapCoordinatorStatus(BleCoordinatorStatus status) {
    switch (status) {
      case BleCoordinatorStatus.idle:
        return BleStatus.initial;
      case BleCoordinatorStatus.scanning:
        return BleStatus.scanning;
      case BleCoordinatorStatus.connecting:
        return BleStatus.connecting;
      case BleCoordinatorStatus.connected:
        return BleStatus.connected;
      case BleCoordinatorStatus.disconnected:
        return BleStatus.disconnected;
      case BleCoordinatorStatus.error:
        return BleStatus.error;
    }
  }

  @override
  Future<void> close() async {
    await _statusSubscription?.cancel();
    await _devicesSubscription?.cancel();
    await _connectionSubscription?.cancel();
    await _notificationSubscription?.cancel();
    await _coordinator.dispose();
    return super.close();
  }
}
