import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/models/user_role.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../../../domain/repositories/device_repository.dart';
import '../../../domain/repositories/user_repository.dart';
import '../../../l10n/app_localizations.dart';

class CreateAccountScreen extends StatefulWidget {
  final String? deviceId;
  final String? deviceName;

  const CreateAccountScreen({
    super.key,
    this.deviceId,
    this.deviceName,
  });

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final UserRole _selectedRole = UserRole.wearer;
  bool _loading = false;

  Future<void> _signIn(Future<dynamic> Function() signInMethod) async {
    setState(() => _loading = true);
    try {
      final user = await signInMethod();
      if (!mounted) return;

      final userRepo = context.read<UserRepository>();
      final deviceRepo = context.read<DeviceRepository>();

      if (_selectedRole == UserRole.wearer) {
        await userRepo.createWearer(
          userId: user.id,
          email: user.email,
          name: user.name,
        );
        final deviceId = widget.deviceId;
        if (deviceId != null && deviceId.isNotEmpty) {
          await deviceRepo.registerDevice(
            bleDeviceId: deviceId,
            name: widget.deviceName ?? 'Opora Device',
            wearerId: user.id,
          );
        }
      }

      if (mounted) context.go('/home');
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final authRepo = context.read<AuthRepository>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: _loading
            ? null
            : BackButton(onPressed: () => context.go('/pairing')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              _buildIllustration(),
              const SizedBox(height: 32),
              Text(
                l10n.createAccountHeading,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.createAccountSubtitle,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 3),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else ...[
                FilledButton.icon(
                  onPressed: () => _signIn(() => authRepo.signInWithGoogle()),
                  icon: const Icon(Icons.g_mobiledata),
                  label: Text(l10n.loginWithGoogle),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _signIn(() => authRepo.signInWithApple()),
                  icon: const Icon(Icons.apple),
                  label: Text(l10n.loginWithApple),
                ),
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    final deviceName = widget.deviceName;

    return Column(
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.08),
                ),
              ),
              Container(
                width: 112,
                height: 112,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
                child: const Icon(
                  Icons.accessibility_new_rounded,
                  size: 56,
                  color: Colors.white,
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success,
                    border: Border.all(color: AppColors.background, width: 2.5),
                  ),
                  child: const Icon(
                    Icons.sensors_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (deviceName != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, size: 15, color: AppColors.success),
                const SizedBox(width: 6),
                Text(
                  deviceName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
