import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/course_service.dart';
import '../models/course.dart';
import '../models/course_status.dart';
import '../models/unit.dart';
import '../models/unit_status.dart';
import '../../../core/state/app_state.dart';
import 'unit_editor_screen.dart';

/// Pantalla de edición/creación de curso.
///
/// Permite editar nombre, descripción, nivel, estado y gestionar unidades.
class CourseEditorScreen extends StatefulWidget {
  final Course? course;

  const CourseEditorScreen({super.key, this.course});

  @override
  State<CourseEditorScreen> createState() => _CourseEditorScreenState();
}

class _CourseEditorScreenState extends State<CourseEditorScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late String _selectedLevel;
  late String _selectedStatus;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.course?.name ?? '');
    _descController = TextEditingController(text: widget.course?.description ?? '');
    _selectedLevel = widget.course?.level.name ?? 'a1';
    _selectedStatus = widget.course?.status.name ?? 'draft';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final desc = _descController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El nombre es obligatorio'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final service = context.read<CourseService>();
      final level = CefrLevel.values.firstWhere(
        (e) => e.name == _selectedLevel,
        orElse: () => CefrLevel.a1,
      );
      final status = CourseStatus.values.firstWhere(
        (e) => e.name == _selectedStatus,
        orElse: () => CourseStatus.draft,
      );

      if (widget.course == null) {
        // Crear nuevo
        final course = Course(
          id: 'course-${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          description: desc.isEmpty ? null : desc,
          level: level,
          status: status,
        );
        await service.createCourse(course);
      } else {
        // Actualizar
        final updated = widget.course!.copyWith(
          name: name,
          description: desc.isEmpty ? null : desc,
          level: level,
          status: status,
        );
        await service.updateCourse(updated);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.course == null
                ? 'Curso creado correctamente'
                : 'Curso actualizado correctamente',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<CourseService>();
    final units = widget.course != null
        ? service.getUnitsByCourse(widget.course!.id)
        : <Unit>[];
    final isEditing = widget.course != null;

    return WillPopScope(
      onWillPop: () async {
        final name = _nameController.text.trim();
        if (name.isEmpty && widget.course == null) return true;
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Editar curso' : 'Nuevo curso'),
          actions: [
            if (_isSaving)
              const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              FilledButton(
                onPressed: _save,
                child: const Text('Guardar'),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- Campos del curso ---
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del curso',
                hintText: 'ej: Español A1',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                hintText: 'Descripción breve del curso',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedLevel,
              decoration: const InputDecoration(
                labelText: 'Nivel CEFR',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
              items: CefrLevel.values.map((level) {
                return DropdownMenuItem(
                  value: level.name,
                  child: Text(level.name.toUpperCase()),
                );
              }).toList(),
              onChanged: (v) => setState(() => _selectedLevel = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
              items: const [
                DropdownMenuItem(value: 'draft', child: Text('Borrador')),
                DropdownMenuItem(value: 'published', child: Text('Publicado')),
                DropdownMenuItem(value: 'archived', child: Text('Archivado')),
              ],
              onChanged: (v) => setState(() => _selectedStatus = v!),
            ),

            const SizedBox(height: 24),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // --- Unidades del curso ---
            Row(
              children: [
                const Text(
                  'Unidades',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '${units.length} unidad${units.length != 1 ? 'es' : ''}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (units.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.note_add_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Sin unidades',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...units.map((unit) {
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
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: unit.status == UnitStatus.published
                            ? Theme.of(context).colorScheme.primaryContainer
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.note,
                        color: unit.status == UnitStatus.published
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    title: Text(
                      unit.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: unit.status == UnitStatus.draft
                            ? null
                            : TextDecoration.lineThrough,
                      ),
                    ),
                    subtitle: Text(
                      '$inductiveCount induct. · $theoryCount teoría · $exerciseCount ejercicios',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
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
                      ],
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
              }),

            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UnitEditorScreen(
                      course: widget.course,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Añadir unidad'),
            ),
          ],
        ),
      ),
    );
  }
}
