import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/course_service.dart';
import '../models/exercise.dart';
import '../models/exercise_type.dart';
import '../models/exercise_difficulty.dart';
import '../models/exercise_group.dart';
import 'exercise_model_select.dart';

/// Editor de ejercicios.
///
/// Permite crear o editar un ejercicio según su tipo.
class ExerciseEditor extends StatefulWidget {
  final String unitId;
  final String groupId;
  final String? exerciseId;
  final ValueChanged<Exercise> onSave;
  final VoidCallback onDelete;

  const ExerciseEditor({
    super.key,
    required this.unitId,
    required this.groupId,
    this.exerciseId,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<ExerciseEditor> createState() => _ExerciseEditorState();
}

class _ExerciseEditorState extends State<ExerciseEditor> {
  late TextEditingController _titleController;
  late TextEditingController _instructionsController;
  late TextEditingController _explanationController;
  late ExerciseType _selectedType;
  late ExerciseDifficulty _difficulty;
  late Map<String, dynamic> _data;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _instructionsController = TextEditingController();
    _explanationController = TextEditingController();
    _selectedType = ExerciseType.singleChoice;
    _difficulty = ExerciseDifficulty.easy;
    _data = {};

    // Si se está editando, cargar datos
    if (widget.exerciseId != null) {
      final service = context.read<CourseService>();
      final unit = service.getUnit(widget.unitId);
      if (unit != null) {
        for (final group in unit.exerciseGroups) {
          if (group.id == widget.groupId) {
            final exercise = _findExercise(group);
            if (exercise != null) {
              _titleController.text = exercise.title ?? '';
              _instructionsController.text = exercise.instructions;
              _explanationController.text = exercise.explanation ?? '';
              _selectedType = exercise.type;
              _difficulty = exercise.difficulty;
              _data = Map.from(exercise.data);
            }
            break;
          }
        }
      }
    }
  }

  Exercise? _findExercise(ExerciseGroup group) {
    // Simplificado: necesitamos buscar por ID
    // En producción, el service debería tener un método getExerciseById
    return null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _instructionsController.dispose();
    _explanationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final instructions = _instructionsController.text.trim();
    if (instructions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Las instrucciones son obligatorias'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final exercise = Exercise(
        id: widget.exerciseId ?? 'exercise-${DateTime.now().millisecondsSinceEpoch}',
        type: _selectedType,
        title: _titleController.text.trim().isEmpty ? null : _titleController.text.trim(),
        instructions: instructions,
        difficulty: _difficulty,
        data: _data,
        explanation: _explanationController.text.trim().isEmpty
            ? null
            : _explanationController.text.trim(),
      );

      widget.onSave(exercise);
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
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  _selectedType.icon,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.exerciseId == null
                      ? 'Nuevo ejercicio'
                      : 'Editar ejercicio',
                  style: theme.textTheme.titleLarge,
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: widget.onDelete,
                  tooltip: 'Eliminar ejercicio',
                ),
              ],
            ),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Tipo de ejercicio
            if (widget.exerciseId == null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.category),
                  title: const Text('Tipo de ejercicio'),
                  subtitle: Text(_selectedType.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final result = await showModalBottomSheet<ExerciseType>(
                      context: context,
                      builder: (ctx) => ExerciseModelSelect(
                        onSelected: (type) => Navigator.pop(ctx, type),
                      ),
                    );
                    if (result != null) {
                      setState(() => _selectedType = result);
                    }
                  },
                ),
              ),

            // Título
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título (opcional)',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 12),

            // Instrucciones
            TextField(
              controller: _instructionsController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Instrucciones',
                hintText: 'ej: Selecciona la respuesta correcta',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 12),

            // Dificultad
            DropdownButtonFormField<ExerciseDifficulty>(
              value: _difficulty,
              decoration: const InputDecoration(
                labelText: 'Dificultad',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
              items: ExerciseDifficulty.values.map((d) {
                return DropdownMenuItem(
                  value: d,
                  child: Text(d.name),
                );
              }).toList(),
              onChanged: (v) => setState(() => _difficulty = v!),
            ),
            const SizedBox(height: 12),

            // Explicación
            TextField(
              controller: _explanationController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Explicación de la solución (opcional)',
                hintText: 'Se muestra al estudiante después de responder',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            ),
            const SizedBox(height: 16),

            // Campos específicos según tipo
            _buildFieldsForType(theme),
            const SizedBox(height: 16),

            // Botones
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldsForType(ThemeData theme) {
    switch (_selectedType) {
      case ExerciseType.singleChoice:
      case ExerciseType.multipleChoice:
        return _buildChoiceFields(theme);
      case ExerciseType.fillBlanks:
        return _buildFillBlanksFields(theme);
      case ExerciseType.orderWords:
        return _buildOrderFields(theme);
      case ExerciseType.matchElements:
        return _buildMatchFields(theme);
      case ExerciseType.freeWrite:
        return _buildFreeWriteFields(theme);
      default:
        return Text(
          'Campos específicos para "${_selectedType.label}" se añadirán en fases posteriores.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
    }
  }

  Widget _buildChoiceFields(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Campos para ${_selectedType.label}',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Enunciado',
            hintText: 'ej: ___ casa es grande',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Opciones (una por línea)',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        TextField(
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'La\nEl\nLos\nUn',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Índice(s) de la(s) respuesta(s) correcta(s), separados por coma',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildFillBlanksFields(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Campos para ${_selectedType.label}',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        TextField(
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Frase con huecos',
            hintText: 'Yo ___ (comer) ayer una manzana',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Respuestas aceptadas',
            hintText: 'comí, Comí',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderFields(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Campos para ${_selectedType.label}',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Palabras (separadas por coma)',
            hintText: 'el, libro, es, interesante',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        ),
      ],
    );
  }

  Widget _buildMatchFields(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Campos para ${_selectedType.label}',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        TextField(
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Pares (izquierda|derecha, uno por línea)',
            hintText: 'gato|el\nflor|la\nlibros|los',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        ),
      ],
    );
  }

  Widget _buildFreeWriteFields(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Campos para ${_selectedType.label}',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        TextField(
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Pregunta / Prompt',
            hintText: 'Escribe una frase usando el pretérito indefinido',
            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        ),
      ],
    );
  }
}
