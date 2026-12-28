import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/course_service.dart';
import '../models/unit_status.dart';
import 'unit_editor_screen.dart';

/// Pantalla de lista de unidades (sin curso seleccionado).
///
/// Muestra todas las unidades con opción de editar.
class UnitListScreen extends StatelessWidget {
  const UnitListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<CourseService>();
    final theme = Theme.of(context);
    final units = service.units;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (service.courses.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Crea primero un curso')),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UnitEditorScreen(course: service.courses.first),
            ),
          );
        },
        tooltip: 'Crear unidad',
        child: const Icon(Icons.add),
      ),
      body: units.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.note_outlined,
                    size: 64,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay unidades',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Primero crea un curso y luego añade unidades',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: units.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final unit = units[index];
                final course = service.getCourse(unit.courseId);
                final inductiveCount = unit.inductiveBlocks.length;
                final theoryCount = unit.theoryBlocks.length;
                final exerciseCount = unit.exerciseGroups.fold<int>(
                  0,
                  (sum, g) => sum + g.exerciseIds.length,
                );

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: unit.status == UnitStatus.published
                            ? theme.colorScheme.primaryContainer
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.note,
                        color: unit.status == UnitStatus.published
                            ? theme.colorScheme.onPrimaryContainer
                            : theme.colorScheme.onSurfaceVariant,
                        size: 28,
                      ),
                    ),
                    title: Text(
                      unit.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (course != null)
                          Text(
                            'Curso: ${course.name}',
                            style: theme.textTheme.bodySmall,
                          ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Chip(
                              label: Text(unit.level.name.toUpperCase()),
                              visualDensity: VisualDensity.compact,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$inductiveCount induct. · $theoryCount teoría · $exerciseCount ejercicios',
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UnitEditorScreen(unit: unit),
                          ),
                        );
                      },
                      tooltip: 'Editar unidad',
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UnitEditorScreen(unit: unit),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
