import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/auth/state/auth_state.dart';
import '../../core/auth/models/user_role.dart';
import '../../core/state/app_state.dart';
import '../../core/models/direction.dart';
import '../learn/learn_screen.dart';
import '../settings/settings_screen.dart';
import '../courses/course_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final auth = context.watch<AuthState>();
    final isAdmin = auth.profile?.hasRole(UserRole.admin) ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verbos ES'),
        actions: [
          IconButton(
            tooltip: app.irregularOnly ? 'Irregulares: ON' : 'Irregulares: OFF',
            onPressed: () => app.setIrregularOnly(!app.irregularOnly),
            icon: Icon(
              app.irregularOnly ? Icons.auto_fix_high : Icons.auto_fix_normal,
            ),
          ),
          IconButton(
            tooltip: app.studyDirection == Direction.esToEn ? 'ES→EN' : 'EN→ES',
            onPressed: () => app.setDirection(
              app.studyDirection == Direction.esToEn
                  ? Direction.enToEs
                  : Direction.esToEn,
            ),
            icon: const Icon(Icons.sync_alt),
          ),
          IconButton(
            tooltip: 'Configuración',
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            tooltip: auth.isAuthenticated ? 'Mi cuenta' : 'Iniciar sesión',
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.pushNamed(context, '/account'),
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: MediaQuery.of(context).size.width > 900 ? 3 : 2,
        childAspectRatio: 1.45,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          // --- MÓDULO 1: Cursos ---
          _HomeCard(
            title: 'Cursos',
            subtitle: 'Ver y realizar cursos publicados',
            icon: Icons.school,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CourseListScreen()),
            ),
            accentColor: Colors.blue,
          ),
          // --- MÓDULO 2: Vocabulario (próximamente) ---
          _HomeCard(
            title: 'Vocabulario',
            subtitle: 'Próximamente — entrenamiento tipo Duolingo',
            icon: Icons.language,
            onTap: null,
            accentColor: Colors.orange,
            disabled: true,
          ),
          // --- MÓDULO 3: Verbos ---
          _HomeCard(
            title: 'Verbos',
            subtitle: 'Conjugación, practicar y aprender',
            icon: Icons.auto_awesome,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LearnScreen()),
            ),
            accentColor: Colors.green,
          ),
          // --- MÓDULO 4: Exámenes DELE/SIELE ---
          _HomeCard(
            title: 'Exámenes',
            subtitle: 'Simulacros DELE y SIELE',
            icon: Icons.workspace_premium,
            onTap: () => Navigator.pushNamed(context, '/exams'),
            accentColor: Colors.purple,
          ),
          // --- MÓDULO 5: Desbloqueables ---
          _HomeCard(
            title: 'Desbloqueables',
            subtitle: 'Niveles, logros y progreso',
            icon: Icons.emoji_events,
            onTap: () => Navigator.pushNamed(context, '/unlockables'),
            accentColor: Colors.amber,
          ),
          if (isAdmin) ...[
            // --- MÓDULO 6: Administración de cursos ---
            _HomeCard(
              title: 'Administración',
              subtitle: 'Crear, editar y publicar cursos',
              icon: Icons.admin_panel_settings,
              onTap: () => Navigator.pushNamed(context, '/admin/courses'),
              accentColor: Colors.teal,
            ),
            // --- MÓDULO 7: Biblioteca léxica ---
            _HomeCard(
              title: 'Biblioteca',
              subtitle: 'Gestionar vocabulario y listas',
              icon: Icons.library_books,
              onTap: () => Navigator.pushNamed(context, '/admin'),
              accentColor: Colors.cyan,
            ),
          ],
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final Color? accentColor;
  final bool disabled;

  const _HomeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
    this.accentColor,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accentColor ?? theme.colorScheme.primary;

    return Card(
      elevation: disabled ? 0 : 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: disabled ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Indicador lateral de color
              Container(
                width: 4,
                height: 36,
                decoration: BoxDecoration(
                  color: disabled ? theme.colorScheme.outlineVariant : color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                icon,
                size: 36,
                color: disabled ? theme.colorScheme.onSurfaceVariant : color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: disabled
                            ? theme.colorScheme.onSurfaceVariant
                            : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: disabled
                            ? theme.colorScheme.onSurfaceVariant
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (!disabled)
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              if (disabled)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Próximamente',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
