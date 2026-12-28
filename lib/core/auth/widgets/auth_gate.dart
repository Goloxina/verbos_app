import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/login_screen.dart';
import '../state/auth_state.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final isLoadingExistingUser =
        auth.status == AuthStatus.loading &&
        auth.authUser != null &&
        !auth.isSigningIn;
    if (auth.status == AuthStatus.initializing || isLoadingExistingUser) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.isAuthenticated ? child : const LoginScreen();
  }
}
