import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/course_service.dart';
import 'course_list_screen.dart';
import 'unit_list_screen.dart';

/// Pantalla principal de administración de cursos.
///
/// Navegación con TabBar entre Cursos y Unidades.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<CourseService>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Administración de Cursos'),
          actions: [
            IconButton(
              tooltip: 'Recargar desde Firebase',
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await service.initialize();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Datos recargados desde Firebase'),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'Estadísticas',
              icon: const Icon(Icons.bar_chart),
              onPressed: () => _showStats(context, service),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.library_books), text: 'Cursos'),
              Tab(icon: Icon(Icons.note), text: 'Unidades'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [CourseListScreen(), UnitListScreen()],
        ),
      ),
    );
  }

  void _showStats(BuildContext context, CourseService service) {
    final courses = service.courses;
    final units = service.units;
    int totalBlocks = 0;
    int totalExercises = 0;

    for (final unit in units) {
      totalBlocks += unit.inductiveBlocks.length + unit.theoryBlocks.length;
      totalExercises += unit.exerciseGroups.fold<int>(
        0,
        (sum, g) => sum + g.exerciseIds.length,
      );
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Estadísticas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StatRow(label: 'Cursos', value: courses.length.toString()),
            _StatRow(label: 'Unidades', value: units.length.toString()),
            _StatRow(
              label: 'Bloques de contenido',
              value: totalBlocks.toString(),
            ),
            _StatRow(label: 'Ejercicios', value: totalExercises.toString()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
