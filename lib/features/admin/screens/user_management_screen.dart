import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/auth/models/permission.dart';
import '../../../core/auth/models/user_profile.dart';
import '../../../core/auth/models/user_role.dart';
import '../../../core/auth/state/auth_state.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  late Future<List<UserProfile>> _profilesFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _profilesFuture = context.read<AuthState>().loadProfiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de usuarios'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<List<UserProfile>>(
        future: _profilesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }
          final profiles = snapshot.data ?? [];
          if (profiles.isEmpty) {
            return const Center(child: Text('No hay usuarios.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              return _UserProfileCard(
                profile: profiles[index],
                onUpdate: _updateProfile,
              );
            },
          );
        },
      ),
    );
  }

  void _reload() {
    setState(() {
      _profilesFuture = context.read<AuthState>().loadProfiles();
    });
  }

  Future<void> _updateProfile(UserProfile profile) async {
    try {
      await context.read<AuthState>().updateProfile(profile);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuario actualizado')),
      );
      _reload();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }
}

class _UserProfileCard extends StatelessWidget {
  const _UserProfileCard({
    required this.profile,
    required this.onUpdate,
  });

  final UserProfile profile;
  final Future<void> Function(UserProfile profile) onUpdate;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(
          profile.displayName.isEmpty ? profile.email : profile.displayName,
        ),
        subtitle: Text(profile.email),
        children: [
          SwitchListTile(
            title: const Text('Cuenta activa'),
            value: profile.isActive,
            onChanged: (value) {
              onUpdate(
                profile.copyWith(status: value ? 'active' : 'suspended'),
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Roles',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          for (final role in UserRole.values)
            SwitchListTile(
              title: Text(_roleLabel(role)),
              value: profile.hasRole(role),
              onChanged: (value) {
                final roles = Set<UserRole>.from(profile.roles);
                if (value) {
                  roles.add(role);
                } else {
                  roles.remove(role);
                }
                onUpdate(profile.copyWith(roles: roles));
              },
            ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Permisos adicionales',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          for (final permission in Permission.values)
            SwitchListTile(
              title: Text(_permissionLabel(permission)),
              subtitle: Text(permission.firestoreValue),
              value:
                  profile.permissionOverrides[permission] ?? false,
              onChanged: (value) {
                final overrides =
                    Map<Permission, bool>.from(profile.permissionOverrides);
                overrides[permission] = value;
                onUpdate(
                  profile.copyWith(permissionOverrides: overrides),
                );
              },
            ),
        ],
      ),
    );
  }

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.superuser:
        return 'Superusuario';
      case UserRole.student:
        return 'Estudiante';
    }
  }

  String _permissionLabel(Permission permission) {
    switch (permission) {
      case Permission.coursesCreate:
        return 'Crear cursos';
      case Permission.coursesManage:
        return 'Administrar cursos';
      case Permission.coursesPublish:
        return 'Publicar cursos';
      case Permission.usersManage:
        return 'Gestionar usuarios';
      case Permission.contentReadAll:
        return 'Ver todo el contenido';
      case Permission.vocabularyManage:
        return 'Administrar vocabulario';
      case Permission.analyticsView:
        return 'Ver estadísticas';
    }
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
