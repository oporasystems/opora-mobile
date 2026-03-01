import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/di/di.dart';
import 'core/restart/restart_widget.dart';
import 'features/ble/data/coordinator/ble_device_coordinator.dart';
import 'features/ble/presentation/bloc/ble_device_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize shared preferences
  final prefs = await SharedPreferences.getInstance();
  final dataSourcePreference = DataSourcePreference(prefs);

  // Initialize BLE coordinator
  final bleCoordinator = BleDeviceCoordinator();

  runApp(
    RestartWidget(
      child: RepositoryScope(
        preference: dataSourcePreference,
        child: RepositoryProvider<BleDeviceCoordinator>(
          create: (_) => bleCoordinator,
          child: BlocProvider<BleDeviceBloc>(
            create: (_) => BleDeviceBloc(coordinator: bleCoordinator),
            child: RepositoryProvider<DataSourcePreference>.value(
              value: dataSourcePreference,
              child: const OporaApp(),
            ),
          ),
        ),
      ),
    ),
  );
}
