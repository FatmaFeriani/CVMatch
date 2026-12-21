import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final bool isLoggedIn;
  final String? name;
  final String? email;
  const AuthState({this.isLoggedIn = false, this.name, this.email});
}

/// Mock auth. Replace the bodies of login/register with FastAPI calls later.
class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    state = AuthState(
      isLoggedIn: true,
      email: email,
      name: email.split('@').first,
    );
  }

  Future<void> register(String name, String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    state = AuthState(isLoggedIn: true, name: name, email: email);
  }

  void logout() => state = const AuthState();
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
