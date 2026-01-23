import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'features/ble/data/coordinator/ble_device_coordinator.dart';
import 'features/ble/presentation/bloc/ble_device_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final bleCoordinator = BleDeviceCoordinator();

  runApp(
    RepositoryProvider<BleDeviceCoordinator>(
      create: (_) => bleCoordinator,
      child: BlocProvider<BleDeviceBloc>(
        create: (_) => BleDeviceBloc(coordinator: bleCoordinator),
        child: const OporaApp(),
      ),
    ),
  );
}
