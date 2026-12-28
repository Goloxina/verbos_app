import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/permission.dart';
import '../models/user_role.dart';
import '../state/auth_state.dart';
import '../../../features/courses/history_screen.dart';
import 'login_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    if (auth.status == AuthStatus.initializing ||
        auth.status == AuthStatus.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!auth.isAuthenticated) return const LoginScreen();

    final profile = auth.profile!;
    final isAdmin = profile.hasRole(UserRole.admin);
    return Scaffold(
      appBar: AppBar(title: const Text('Mi cuenta')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(
              profile.displayName.isEmpty ? profile.email : profile.displayName,
            ),
            subtitle: Text(profile.email),
          ),
          const Divider(),
          Text('Roles', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: profile.roles
                .map((role) => Chip(label: Text(role.name)))
                .toList(),
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial de cursos'),
            subtitle: const Text('Cursos iniciados y unidades completadas'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CourseHistoryScreen()),
            ),
          ),
          const Divider(),
          if (isAdmin && auth.can(Permission.usersManage))
            ListTile(
              leading: const Icon(Icons.manage_accounts),
              title: const Text('Gestionar usuarios'),
              onTap: () => Navigator.pushNamed(context, '/admin/users'),
            ),
          if (isAdmin && auth.can(Permission.coursesManage))
            ListTile(
              leading: const Icon(Icons.library_books),
              title: const Text('Administración de cursos'),
              onTap: () => Navigator.pushNamed(context, '/admin/courses'),
            ),
          if (isAdmin && auth.can(Permission.vocabularyManage))
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Biblioteca léxica'),
              onTap: () => Navigator.pushNamed(context, '/admin'),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Cerrar sesión'),
            onTap: () async {
              await auth.signOut();
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
