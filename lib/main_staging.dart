import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/di/di.dart';
import 'core/restart/restart_widget.dart';
import 'domain/repositories/auth_repository.dart';
import 'features/ble/data/coordinator/ble_device_coordinator.dart';
import 'features/ble/presentation/bloc/ble_device_bloc.dart';
import 'firebase_options_staging.dart';
import 'navigation/auth_notifier.dart';
import 'navigation/deep_link_notifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: StagingFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  final dataSourcePreference = DataSourcePreference(prefs);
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
              child: const _NavigationBootstrap(),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Created inside the widget tree so it is disposed and recreated
/// when [RestartWidget] restarts the app (e.g. after switching data source).
class _NavigationBootstrap extends StatefulWidget {
  const _NavigationBootstrap();

  @override
  State<_NavigationBootstrap> createState() => _NavigationBootstrapState();
}

class _NavigationBootstrapState extends State<_NavigationBootstrap> {
  late final AuthNotifier _authNotifier;
  late final DeepLinkNotifier _deepLinkNotifier;

  @override
  void initState() {
    super.initState();
    _authNotifier = AuthNotifier(context.read<AuthRepository>());
    _deepLinkNotifier = DeepLinkNotifier();
  }

  @override
  void dispose() {
    _authNotifier.dispose();
    _deepLinkNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OporaApp(
      authNotifier: _authNotifier,
      deepLinkNotifier: _deepLinkNotifier,
    );
  }
}
