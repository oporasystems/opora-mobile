import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/repositories/auth_repository.dart';
import '../../debug/presentation/debug_menu_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int _tapCount = 0;
  DateTime? _firstTapTime;

  void _onIconTap() {
    final now = DateTime.now();
    if (_firstTapTime == null ||
        now.difference(_firstTapTime!) > const Duration(seconds: 3)) {
      _firstTapTime = now;
      _tapCount = 1;
    } else {
      _tapCount++;
    }

    if (_tapCount >= 5) {
      _tapCount = 0;
      _firstTapTime = null;
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(builder: (_) => const DebugMenuScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authRepo = context.read<AuthRepository>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _onIconTap,
                  child: const Icon(Icons.shield_outlined, size: 80),
                ),
                const SizedBox(height: 24),
                Text(
                  'Opora',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to continue',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 48),
                _SignInButton(
                  label: 'Continue with Google',
                  icon: Icons.g_mobiledata,
                  onPressed: () async {
                    await authRepo.signInWithGoogle();
                    if (context.mounted) context.go('/home');
                  },
                ),
                const SizedBox(height: 16),
                _SignInButton(
                  label: 'Continue with Apple',
                  icon: Icons.apple,
                  onPressed: () async {
                    await authRepo.signInWithApple();
                    if (context.mounted) context.go('/home');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignInButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _SignInButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: Icon(icon),
        label: Text(label),
        onPressed: onPressed,
      ),
    );
  }
}
