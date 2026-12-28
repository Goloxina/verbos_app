import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/course_service.dart';
import '../models/course.dart';
import '../models/unit.dart';
import '../models/unit_status.dart';
import '../models/content_block.dart';
import '../models/content_type.dart';
import '../models/exercise_group.dart';
import '../../../core/state/app_state.dart';
import 'block_editor.dart';
import 'exercise_editor.dart';
import 'widgets/content_tab.dart';
import 'widgets/exercises_tab.dart';

/// Pantalla de edición/creación de unidad.
///
/// Editor principal con 3 tabs: Inductiva, Teoría, Ejercicios.
class UnitEditorScreen extends StatefulWidget {
  final Unit? unit;
  final Course? course; // Si es null, se crea nueva unidad

  const UnitEditorScreen({super.key, this.unit, this.course});

  @override
  State<UnitEditorScreen> createState() => _UnitEditorScreenState();
}

class _UnitEditorScreenState extends State<UnitEditorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late String _selectedLevel;
  late String _selectedStatus;
  late String _selectedCourseId;
  late bool _isFreemium;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _nameController = TextEditingController(text: widget.unit?.name ?? '');
    _descController = TextEditingController(
      text: widget.unit?.description ?? '',
    );
    _selectedLevel = widget.unit?.level.name ?? 'a1';
    _selectedStatus = widget.unit?.status.name ?? 'draft';
    _selectedCourseId = widget.unit?.courseId ?? (widget.course?.id ?? '');
    _isFreemium = widget.unit?.isFreemium ?? false;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El nombre es obligatorio'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedCourseId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes seleccionar un curso'),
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
      final status = UnitStatus.values.firstWhere(
        (e) => e.name == _selectedStatus,
        orElse: () => UnitStatus.draft,
      );

      if (widget.unit == null) {
        final unit = Unit(
          id: 'unit-${DateTime.now().millisecondsSinceEpoch}',
          name: name,
          description: _descController.text.trim().isEmpty
              ? null
              : _descController.text.trim(),
          courseId: _selectedCourseId,
          level: level,
          status: status,
          isFreemium: _isFreemium,
        );
        await service.createUnit(unit);
      } else {
        final updated = widget.unit!.copyWith(
          name: name,
          description: _descController.text.trim().isEmpty
              ? null
              : _descController.text.trim(),
          level: level,
          status: status,
          courseId: _selectedCourseId,
          isFreemium: _isFreemium,
        );
        await service.updateUnit(updated);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.unit == null
                ? 'Unidad creada correctamente'
                : 'Unidad actualizada correctamente',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showAddBlockDialog(BuildContext context, bool isInductive) {
    final service = context.read<CourseService>();
    final unit = widget.unit;
    if (unit == null) return;

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxHeight: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Añadir bloque ${isInductive ? "inductivo" : "de teoría"}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...ContentType.values.map((type) {
              return ListTile(
                leading: Icon(type.icon),
                title: Text(type.label),
                onTap: () {
                  final block = ContentBlock(
                    id: 'block-${DateTime.now().millisecondsSinceEpoch}',
                    type: type,
                  );
                  Navigator.pop(ctx);
                  service.addContentBlock(
                    unit.id,
                    block,
                    isInductive: isInductive,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Bloque "${type.label}" añadido'),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showAddExerciseGroupDialog(BuildContext context) {
    final service = context.read<CourseService>();
    final unit = widget.unit;
    if (unit == null) return;

    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo grupo de ejercicios'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nombre del grupo',
            hintText: 'ej: Ejercicios de reconocimiento',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              final group = ExerciseGroup(
                id: 'group-${DateTime.now().millisecondsSinceEpoch}',
                title: name,
              );
              await service.createExerciseGroup(unit.id, group);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (!context.mounted) return;
              _showExerciseEditor(context, unit.id, group.id, null);
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  void _showBlockEditor(
    BuildContext context,
    ContentBlock block,
    bool isInductive,
  ) {
    final service = context.read<CourseService>();
    final unit = widget.unit!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => BlockEditor(
        block: block,
        onSave: (updated) {
          service.updateContentBlock(
            unit.id,
            block.id,
            updated,
            isInductive: isInductive,
          );
          Navigator.pop(ctx);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Bloque actualizado')));
        },
        onDelete: () {
          service.removeContentBlock(
            unit.id,
            block.id,
            isInductive: isInductive,
          );
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _showExerciseEditor(
    BuildContext context,
    String unitId,
    String groupId,
    String? exerciseId,
  ) {
    final service = context.read<CourseService>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => ExerciseEditor(
        unitId: unitId,
        groupId: groupId,
        exerciseId: exerciseId,
        onSave: (exercise) async {
          try {
            if (exerciseId == null) {
              await service.addExerciseToGroup(unitId, groupId, exercise);
            } else {
              await service.updateExercise(unitId, exerciseId, exercise);
            }
            if (!ctx.mounted) return;
            Navigator.pop(ctx);
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Ejercicio guardado')));
          } catch (error) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No se pudo guardar el ejercicio: $error'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        onDelete: () {
          if (exerciseId != null) {
            service.removeExerciseFromGroup(unitId, groupId, exerciseId);
          }
          Navigator.pop(ctx);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<CourseService>();
    final unit = widget.unit;
    final isEditing = unit != null;

    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Editar unidad' : 'Nueva unidad'),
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
              FilledButton(onPressed: _save, child: const Text('Guardar')),
          ],
          bottom: isEditing
              ? TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(icon: Icon(Icons.lightbulb_outline), text: 'Inductiva'),
                    Tab(icon: Icon(Icons.menu_book), text: 'Teoría'),
                    Tab(icon: Icon(Icons.fitness_center), text: 'Ejercicios'),
                  ],
                )
              : null,
        ),
        body: unit == null
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Datos de la unidad',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la unidad',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Descripción',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedLevel,
                          decoration: const InputDecoration(
                            labelText: 'Nivel CEFR',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                          ),
                          items: CefrLevel.values.map((level) {
                            return DropdownMenuItem(
                              value: level.name,
                              child: Text(level.name.toUpperCase()),
                            );
                          }).toList(),
                          onChanged: (v) => setState(() => _selectedLevel = v!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Estado',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'draft',
                              child: Text('Borrador'),
                            ),
                            DropdownMenuItem(
                              value: 'published',
                              child: Text('Publicado'),
                            ),
                            DropdownMenuItem(
                              value: 'archived',
                              child: Text('Archivado'),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _selectedStatus = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    title: const Text('Contenido freemium'),
                    subtitle: const Text(
                      'Disponible sin compra ni suscripción',
                    ),
                    value: _isFreemium,
                    onChanged: (value) =>
                        setState(() => _isFreemium = value),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue:
                        _selectedCourseId.isEmpty && service.courses.isNotEmpty
                        ? service.courses.first.id
                        : _selectedCourseId,
                    decoration: const InputDecoration(
                      labelText: 'Curso',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    items: service.courses.map((course) {
                      return DropdownMenuItem(
                        value: course.id,
                        child: Text(course.name),
                      );
                    }).toList(),
                    onChanged: (v) =>
                        setState(() => _selectedCourseId = v ?? ''),
                  ),
                ],
              )
            : Column(
                children: [
                  // --- Campos generales de la unidad ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nombre de la unidad',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _descController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Descripción',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedLevel,
                                decoration: const InputDecoration(
                                  labelText: 'Nivel CEFR',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(12),
                                    ),
                                  ),
                                ),
                                items: CefrLevel.values.map((level) {
                                  return DropdownMenuItem(
                                    value: level.name,
                                    child: Text(level.name.toUpperCase()),
                                  );
                                }).toList(),
                                onChanged: (v) =>
                                    setState(() => _selectedLevel = v!),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedStatus,
                                decoration: const InputDecoration(
                                  labelText: 'Estado',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(12),
                                    ),
                                  ),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'draft',
                                    child: Text('Borrador'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'published',
                                    child: Text('Publicado'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'archived',
                                    child: Text('Archivado'),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _selectedStatus = v!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          title: const Text('Contenido freemium'),
                          subtitle: const Text(
                            'Disponible sin compra ni suscripción',
                          ),
                          value: _isFreemium,
                          onChanged: (value) =>
                              setState(() => _isFreemium = value),
                        ),
                        DropdownButtonFormField<String>(
                          initialValue:
                              _selectedCourseId.isEmpty &&
                                  service.courses.isNotEmpty
                              ? service.courses.first.id
                              : _selectedCourseId,
                          decoration: const InputDecoration(
                            labelText: 'Curso',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                          ),
                          items: service.courses.map((course) {
                            return DropdownMenuItem(
                              value: course.id,
                              child: Text(course.name),
                            );
                          }).toList(),
                          onChanged: (v) =>
                              setState(() => _selectedCourseId = v ?? ''),
                        ),
                      ],
                    ),
                  ),

                  // --- Tabs de contenido ---
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // Tab 1: Inductiva
                        ContentTab(
                          blocks: unit.inductiveBlocks,
                          isInductive: true,
                          onAdd: () => _showAddBlockDialog(context, true),
                          onEdit: (block) =>
                              _showBlockEditor(context, block, true),
                          onRemove: (id) => service.removeContentBlock(
                            unit.id,
                            id,
                            isInductive: true,
                          ),
                          onReorder: (newBlocks) {
                            final blockIds = newBlocks
                                .map((b) => b.id)
                                .toList();
                            service.reorderContentBlocks(
                              unit.id,
                              blockIds,
                              isInductive: true,
                            );
                          },
                        ),
                        // Tab 2: Teoría
                        ContentTab(
                          blocks: unit.theoryBlocks,
                          isInductive: false,
                          onAdd: () => _showAddBlockDialog(context, false),
                          onEdit: (block) =>
                              _showBlockEditor(context, block, false),
                          onRemove: (id) => service.removeContentBlock(
                            unit.id,
                            id,
                            isInductive: false,
                          ),
                          onReorder: (newBlocks) {
                            final blockIds = newBlocks
                                .map((b) => b.id)
                                .toList();
                            service.reorderContentBlocks(
                              unit.id,
                              blockIds,
                              isInductive: false,
                            );
                          },
                        ),
                        // Tab 3: Ejercicios
                        ExercisesTab(
                          groups: unit.exerciseGroups,
                          exercises: unit.exercises,
                          onAddGroup: () =>
                              _showAddExerciseGroupDialog(context),
                          onAddExercise: (groupId) => _showExerciseEditor(
                            context,
                            unit.id,
                            groupId,
                            null,
                          ),
                          onEditExercise: (groupId, exerciseId) =>
                              _showExerciseEditor(
                                context,
                                unit.id,
                                groupId,
                                exerciseId,
                              ),
                          onRemoveExercise: (groupId, exerciseId) =>
                              service.removeExerciseFromGroup(
                                unit.id,
                                groupId,
                                exerciseId,
                              ),
                          onRemoveGroup: (groupId) =>
                              service.deleteExerciseGroup(unit.id, groupId),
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
