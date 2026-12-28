import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/state/auth_state.dart';
import 'models/course.dart';
import 'services/course_service.dart';

class CourseHistoryScreen extends StatelessWidget {
  const CourseHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final courseService = context.watch<CourseService>();
    final entries = auth.courseHistory.entries.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de cursos')),
      body: entries.isEmpty
          ? const _EmptyHistory()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final entry = entries[index];
                final course = courseService.getCourse(entry.courseId);
                final publishedUnits = courseService.getPublishedUnitsByCourse(
                  entry.courseId,
                );
                final completed = entry.isCourseCompleted(
                  publishedUnits.map((unit) => unit.id).toList(),
                );
                return _CourseHistoryCard(
                  course: course,
                  courseId: entry.courseId,
                  completedUnitCount: entry.completedUnitIds.length,
                  startedUnitCount: entry.startedUnitIds.length,
                  totalUnitCount: publishedUnits.length,
                  completed: completed,
                  updatedAt: entry.updatedAt,
                );
              },
            ),
    );
  }
}

class _CourseHistoryCard extends StatelessWidget {
  const _CourseHistoryCard({
    required this.course,
    required this.courseId,
    required this.completedUnitCount,
    required this.startedUnitCount,
    required this.totalUnitCount,
    required this.completed,
    required this.updatedAt,
  });

  final Course? course;
  final String courseId;
  final int completedUnitCount;
  final int startedUnitCount;
  final int totalUnitCount;
  final bool completed;
  final DateTime updatedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = course?.name ?? 'Curso $courseId';
    final date =
        '${updatedAt.day.toString().padLeft(2, '0')}/'
        '${updatedAt.month.toString().padLeft(2, '0')}/'
        '${updatedAt.year}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: completed
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.secondaryContainer,
              child: Icon(
                completed ? Icons.check_circle : Icons.schedule,
                color: completed
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    completed ? 'Curso completado' : 'En progreso',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: completed
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$completedUnitCount de $totalUnitCount unidades completadas'
                    ' · $startedUnitCount iniciadas',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Última actividad: $date',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Todavía no has iniciado cursos',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Cuando abras una unidad, aparecerá aquí.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
