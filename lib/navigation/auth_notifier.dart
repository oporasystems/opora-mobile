import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/models/user.dart';
import '../domain/repositories/auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  final AuthRepository _authRepository;

  User? currentUser;
  bool isInitialized = false;

  StreamSubscription<User?>? _subscription;

  AuthNotifier(this._authRepository) {
    _subscription = _authRepository.authStateChanges.listen((user) {
      currentUser = user;
      isInitialized = true;
      notifyListeners();
    });
  }

  bool get isLoggedIn => currentUser != null;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
