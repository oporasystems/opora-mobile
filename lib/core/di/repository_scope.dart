import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/repositories.dart';
import 'data_source_preference.dart';
import 'repository_container.dart';

/// Widget that creates and provides all repositories to the widget tree.
///
/// Uses [DataSourcePreference] to determine which implementations to create.
/// Recreates the container (and all repositories) when the widget is disposed
/// and remounted — which happens when [RestartWidget] restarts the app.
class RepositoryScope extends StatefulWidget {
  final DataSourcePreference preference;
  final Widget child;

  const RepositoryScope({
    super.key,
    required this.preference,
    required this.child,
  });

  @override
  State<RepositoryScope> createState() => _RepositoryScopeState();
}

class _RepositoryScopeState extends State<RepositoryScope> {
  late final RepositoryContainer _container;

  @override
  void initState() {
    super.initState();
    _container = RepositoryContainer(mode: widget.preference.mode);
    if (widget.preference.isMock) _container.seedDemoData();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<RepositoryContainer>.value(value: _container),
        RepositoryProvider<AuthRepository>.value(value: _container.authRepository),
        RepositoryProvider<UserRepository>.value(value: _container.userRepository),
        RepositoryProvider<DeviceRepository>.value(value: _container.deviceRepository),
        RepositoryProvider<ConnectionRepository>.value(value: _container.connectionRepository),
        RepositoryProvider<EventRepository>.value(value: _container.eventRepository),
        RepositoryProvider<DeviceLogRepository>.value(value: _container.deviceLogRepository),
      ],
      child: widget.child,
    );
  }
}
