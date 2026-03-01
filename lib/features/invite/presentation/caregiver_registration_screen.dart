import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/connection.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/repositories/connection_repository.dart';

class CaregiverRegistrationScreen extends StatefulWidget {
  final String code;

  const CaregiverRegistrationScreen({super.key, required this.code});

  @override
  State<CaregiverRegistrationScreen> createState() =>
      _CaregiverRegistrationScreenState();
}

class _CaregiverRegistrationScreenState
    extends State<CaregiverRegistrationScreen> {
  Connection? _connection;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConnection();
  }

  Future<void> _loadConnection() async {
    try {
      final repo = context.read<ConnectionRepository>();
      final connection = await repo.getConnectionByInviteCode(widget.code);
      setState(() {
        _connection = connection;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _accept() async {
    final authRepo = context.read<AuthRepository>();
    final connRepo = context.read<ConnectionRepository>();
    final connection = _connection;
    if (connection == null) return;

    try {
      final user = await authRepo.getCurrentUser();
      if (user == null) {
        // Sign in first, then activate
        await authRepo.signInWithGoogle();
        final signedIn = await authRepo.getCurrentUser();
        if (signedIn == null || !mounted) return;
        await connRepo.activateConnection(
          connectionId: connection.id,
          caregiverId: signedIn.id,
        );
      } else {
        await connRepo.activateConnection(
          connectionId: connection.id,
          caregiverId: user.id,
        );
      }
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accept Invite')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text('Error: $_error'));
    }

    final connection = _connection;
    if (connection == null) {
      return const Center(child: Text('Invite not found or already used.'));
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.link, size: 64),
            const SizedBox(height: 24),
            Text(
              'Wearer ID: ${connection.wearerId}',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Invite code: ${connection.inviteCode}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _accept,
                child: const Text('Accept & Connect'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
