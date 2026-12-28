import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/permission.dart';
import '../state/auth_state.dart';

class PermissionGuard extends StatelessWidget {
  const PermissionGuard({
    super.key,
    required this.permission,
    required this.child,
  });

  final Permission permission;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    if (auth.status == AuthStatus.initializing ||
        auth.status == AuthStatus.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (auth.can(permission)) return child;
    return _AccessDeniedScreen(
      isSignedOut: auth.status == AuthStatus.signedOut,
      message: auth.error,
    );
  }
}

class _AccessDeniedScreen extends StatelessWidget {
  const _AccessDeniedScreen({
    required this.isSignedOut,
    this.message,
  });

  final bool isSignedOut;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso restringido')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 64),
              const SizedBox(height: 16),
              Text(
                isSignedOut
                    ? 'Inicia sesión para acceder.'
                    : 'Tu cuenta no tiene permiso para esta sección.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(message!, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  if (isSignedOut) {
                    Navigator.pushNamed(context, '/login');
                  } else {
                    Navigator.pop(context);
                  }
                },
                child: Text(isSignedOut ? 'Iniciar sesión' : 'Volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
