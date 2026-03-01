import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/connection.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/repositories/connection_repository.dart';
import '../../../l10n/app_localizations.dart';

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
      var user = await authRepo.getCurrentUser();
      if (user == null) {
        await authRepo.signInWithGoogle();
        user = await authRepo.getCurrentUser();
        if (user == null || !mounted) return;
      }
      await connRepo.activateConnection(
        connectionId: connection.id,
        caregiverId: user.id,
      );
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
    final l10n = L10n.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inviteTitle)),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(L10n l10n) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text('Error: $_error'));
    }

    final connection = _connection;
    if (connection == null) {
      return Center(child: Text(l10n.inviteNotFound));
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
              l10n.inviteWearerId(connection.wearerId),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.inviteCode(connection.inviteCode),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _accept,
                child: Text(l10n.inviteAccept),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
