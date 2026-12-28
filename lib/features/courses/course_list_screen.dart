import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/state/auth_state.dart';
import 'models/course.dart';
import 'models/unit.dart';
import 'services/course_service.dart';
import 'unit_player_screen.dart';

class CourseListScreen extends StatelessWidget {
  const CourseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<CourseService>();
    final courses = service.getPublishedCourses();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Cursos')),
      body: courses.isEmpty
          ? _EmptyCourses(theme: theme)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: courses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final course = courses[index];
                return _CourseCard(
                  course: course,
                  unitCount: service
                      .getPublishedUnitsByCourse(course.id)
                      .length,
                );
              },
            ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Course course;
  final int unitCount;

  const _CourseCard({
    required this.course,
    required this.unitCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _PublishedCourseUnitsScreen(course: course),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.school,
                  color: theme.colorScheme.onPrimaryContainer,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (course.description?.isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      Text(
                        course.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '$unitCount unidad${unitCount == 1 ? '' : 'es'}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

}

class _PublishedCourseUnitsScreen extends StatelessWidget {
  final Course course;

  const _PublishedCourseUnitsScreen({required this.course});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<CourseService>();
    final units = service.getPublishedUnitsByCourse(course.id);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(course.name)),
      body: units.isEmpty
          ? _EmptyUnits(theme: theme)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: units.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final unit = units[index];
                return _UnitCard(unit: unit);
              },
            ),
    );
  }
}

class _UnitCard extends StatelessWidget {
  final Unit unit;

  const _UnitCard({required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthState>();
    final canAccess = auth.canAccessSection(
      courseId: unit.courseId,
      sectionId: unit.id,
      isFreemium: unit.isFreemium,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          foregroundColor: theme.colorScheme.onSecondaryContainer,
          child: const Icon(Icons.play_arrow),
        ),
        title: Text(
          unit.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: unit.description?.isNotEmpty == true
            ? Text(
                unit.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            : Text(
                '${unit.exerciseCount} ejercicios',
                style: theme.textTheme.bodySmall,
              ),
        trailing: Icon(
          Icons.chevron_right,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        onTap: () {
          if (!canAccess) {
            _showLockedDialog(context, auth);
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UnitPlayerScreen(unit: unit),
            ),
          );
        },
      ),
    );
  }

  void _showLockedDialog(BuildContext context, AuthState auth) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Contenido bloqueado'),
        content: Text(
          auth.isAuthenticated
              ? 'Esta sección no está incluida en tu acceso actual.'
              : 'Inicia sesión para comprobar tus accesos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
          if (!auth.isAuthenticated)
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushNamed(context, '/login');
              },
              child: const Text('Iniciar sesión'),
            ),
        ],
      ),
    );
  }
}

class _EmptyCourses extends StatelessWidget {
  final ThemeData theme;

  const _EmptyCourses({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.school_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No hay cursos publicados',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Los cursos aparecerán aquí cuando se publiquen desde administración.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyUnits extends StatelessWidget {
  final ThemeData theme;

  const _EmptyUnits({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.article_outlined,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No hay unidades publicadas',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Este curso todavía no tiene contenido disponible para alumnos.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
