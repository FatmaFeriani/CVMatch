import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/api.dart';

class AuthState {
  const AuthState({this.id, this.name, this.email, this.role});
  factory AuthState.fromUser(Map<String, dynamic> u) => AuthState(
        id: u['id'] as String,
        name: u['name'] as String,
        email: u['email'] as String,
        role: u['role'] as String,
      );
  final String? id;
  final String? name;
  final String? email;
  final String? role; // candidate | recruiter
  bool get isLoggedIn => id != null;
  bool get isRecruiter => role == 'recruiter';
}

const _storage = FlutterSecureStorage();
const _tokenKey = 'auth_token';

class AuthNotifier extends Notifier<AuthState> {
  ApiClient get _api => ref.read(apiProvider);

  @override
  AuthState build() {
    // An expired or revoked token signs the user out.
    ref.watch(apiProvider).onUnauthorized = _clear;
    return const AuthState();
  }

  /// Signs back in with the stored token, if it is still valid.
  Future<void> restore() async {
    try {
      final token = await _storage.read(key: _tokenKey);
      if (token == null) return;
      _api.token = token;
      state = AuthState.fromUser(await _api.me());
    } catch (_) {
      // Offline or invalid token: show the welcome screen.
      _api.token = null;
    }
  }

  Future<void> login(String email, String password) async =>
      _start(await _api.login(email, password));

  Future<void> register(
          String name, String email, String password, String role) async =>
      _start(await _api.register(name, email, password, role));

  Future<void> _start(Map<String, dynamic> session) async {
    final token = session['token'] as String;
    _api.token = token;
    try {
      await _storage.write(key: _tokenKey, value: token);
    } catch (_) {
      // Still signed in; the session just will not survive a restart.
    }
    state = AuthState.fromUser(session['user'] as Map<String, dynamic>);
  }

  /// Ends the session on the server, then on this device.
  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {
      // Offline: still sign out here. The server session expires by itself.
    }
    await _clear();
  }

  Future<void> _clear() async {
    _api.token = null;
    state = const AuthState();
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {}
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
