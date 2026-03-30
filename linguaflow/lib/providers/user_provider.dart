import 'dart:async';

import 'package:flutter/material.dart';
import 'package:linguaflow/services/supabase_backend.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProvider extends ChangeNotifier {
  UserProvider(this._backend);

  final SupabaseBackend _backend;
  StreamSubscription<AuthState>? _authSubscription;

  String? _username;
  String? _email;
  String? _userId;
  bool _initialized = false;
  String? _authMessage;

  String get username => _username ?? 'User';
  String get email => _email ?? '';
  String? get activeUserId => _userId;
  bool get initialized => _initialized;
  bool get isAuthenticated => _userId != null;
  String? get authMessage => _authMessage;

  Future<void> initialize() async {
    _authSubscription ??= _backend.authStateChanges.listen((_) {
      _refreshFromSession();
    });

    await _refreshFromSession();
    _initialized = true;
    notifyListeners();
  }

  Future<bool> createAccount({
    required String newUsername,
    required String newEmail,
    required String newPassword,
  }) async {
    _authMessage = null;

    final result = await _backend.signUp(
      username: newUsername.trim(),
      email: newEmail.trim(),
      password: newPassword,
    );

    _authMessage = result.message;

    if (result.status != AuthResultStatus.success) {
      notifyListeners();
      return false;
    }

    await _refreshFromSession();
    notifyListeners();
    return true;
  }

  Future<bool> signIn({
    required String newEmail,
    required String newPassword,
  }) async {
    _authMessage = null;

    final result = await _backend.signIn(
      email: newEmail.trim(),
      password: newPassword,
    );

    _authMessage = result.message;

    if (result.status != AuthResultStatus.success) {
      notifyListeners();
      return false;
    }

    await _refreshFromSession();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _backend.signOut();
    _clearSession();
    notifyListeners();
  }

  Future<void> _refreshFromSession() async {
    final profile = await _backend.getCurrentProfile();
    if (profile == null) {
      _clearSession();
      return;
    }

    _userId = profile.userId;
    _username = profile.username;
    _email = profile.email;
  }

  void _clearSession() {
    _userId = null;
    _username = null;
    _email = null;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
