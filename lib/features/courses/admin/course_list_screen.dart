import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/course_service.dart';
import '../models/course.dart';
import '../models/course_status.dart';
import '../models/unit_status.dart';
import 'course_editor_screen.dart';
import 'widgets/status_badge.dart';

/// Pantalla de lista de cursos.
///
/// Muestra cursos con opciones de crear, editar y eliminar.
class CourseListScreen extends StatelessWidget {
  const CourseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<CourseService>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CourseEditorScreen()),
          );
        },
        tooltip: 'Crear curso',
        child: const Icon(Icons.add),
      ),
      body: service.courses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.library_books_outlined,
                    size: 64,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay cursos',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pulsa + para crear un curso',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: service.courses.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final course = service.courses[index];
                final units = service.getUnitsByCourse(course.id);
                final publishedUnits = units
                    .where((u) => u.status == UnitStatus.published)
                    .length;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.school,
                        color: theme.colorScheme.onPrimaryContainer,
                        size: 28,
                      ),
                    ),
                    title: Text(
                      course.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (course.description != null &&
                            course.description!.isNotEmpty)
                          Text(
                            course.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Chip(
                              label: Text(course.level.name.toUpperCase()),
                              visualDensity: VisualDensity.compact,
                            ),
                            const SizedBox(width: 4),
                            Chip(
                              label: Text(
                                '${units.length} unidad${units.length != 1 ? 'es' : ''}',
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            if (publishedUnits > 0) ...[
                              const SizedBox(width: 4),
                              Chip(
                                label: Text('$publishedUnits publicadas'),
                                visualDensity: VisualDensity.compact,
                                backgroundColor: Colors.green.withValues(
                                  alpha: 0.15,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusBadge(
                          status: course.status.name,
                          isPublished: course.status == CourseStatus.published,
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CourseEditorScreen(course: course),
                              ),
                            );
                          },
                          tooltip: 'Editar',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20),
                          onPressed: () => _confirmDelete(context, course),
                          tooltip: 'Eliminar',
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CourseEditorScreen(course: course),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  void _confirmDelete(BuildContext context, Course course) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar curso'),
        content: Text('¿Eliminar "${course.name}" y todas sus unidades?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              context.read<CourseService>().deleteCourse(course.id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
