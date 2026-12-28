import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/exercise.dart';
import '../models/exercise_difficulty.dart';
import '../models/exercise_type.dart';
import '../services/course_service.dart';
import 'exercise_model_select.dart';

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
  late TextEditingController _promptController;
  late TextEditingController _optionsController;
  late TextEditingController _correctController;
  late TextEditingController _acceptedController;
  late TextEditingController _contextController;
  late TextEditingController _sourceController;
  late TextEditingController _targetController;
  late TextEditingController _pairsController;
  late TextEditingController _categoriesController;
  late TextEditingController _itemsController;
  late TextEditingController _errorController;
  late TextEditingController _correctionController;
  late TextEditingController _audioController;
  late TextEditingController _imageController;
  final List<TextEditingController> _blankAnswerControllers = [];
  final List<bool> _blankAcceptsEmpty = [];
  late ExerciseType _selectedType;
  late ExerciseDifficulty _difficulty;
  String _translationLanguage = 'en';
  final Map<String, _TranslationFields> _translationFields = {
    'en': _TranslationFields(),
    'ru': _TranslationFields(),
  };
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _instructionsController = TextEditingController();
    _explanationController = TextEditingController();
    _promptController = TextEditingController();
    _optionsController = TextEditingController();
    _correctController = TextEditingController();
    _acceptedController = TextEditingController();
    _contextController = TextEditingController();
    _sourceController = TextEditingController();
    _targetController = TextEditingController();
    _pairsController = TextEditingController();
    _categoriesController = TextEditingController();
    _itemsController = TextEditingController();
    _errorController = TextEditingController();
    _correctionController = TextEditingController();
    _audioController = TextEditingController();
    _imageController = TextEditingController();

    _selectedType = ExerciseType.singleChoice;
    _difficulty = ExerciseDifficulty.easy;

    if (widget.exerciseId != null) {
      final exercise = context.read<CourseService>().getExercise(
        widget.unitId,
        widget.exerciseId!,
      );
      if (exercise != null) {
        _loadExercise(exercise);
      }
    }
  }

  void _loadExercise(Exercise exercise) {
    _selectedType = exercise.type;
    _difficulty = exercise.difficulty;
    _titleController.text = exercise.title ?? '';
    _instructionsController.text = exercise.instructions;
    _explanationController.text = exercise.explanation ?? '';
    for (final entry in exercise.translations.entries) {
      final fields = _translationFields[entry.key];
      if (fields == null) continue;
      final translation = entry.value;
      fields.title.text = translation['title'] as String? ?? '';
      fields.instructions.text = translation['instructions'] as String? ?? '';
      fields.explanation.text = translation['explanation'] as String? ?? '';
      final translatedData = translation['data'];
      if (translatedData is Map) {
        fields.primary.text =
            (translatedData['text'] ??
                    translatedData['prompt'] ??
                    translatedData['sourceText'] ??
                    translatedData['sentence'] ??
                    translatedData['correctSentence'] ??
                    '')
                .toString();
        fields.secondary.text =
            (translatedData['targetText'] ??
                    translatedData['context'] ??
                    translatedData['correction'] ??
                    '')
                .toString();
        final options = translatedData['options'];
        if (options is List) {
          fields.options.text = options.join('\n');
        }
      }
    }

    final data = exercise.data;
    _promptController.text = _string(data, 'prompt', 'text');
    if (exercise.type == ExerciseType.fillBlanks) {
      _sourceController.text = data['text'] as String? ?? '';
    } else {
      _sourceController.text = _string(data, 'sourceText', 'sentence');
    }
    _targetController.text = _string(data, 'targetText', 'correctSentence');
    _contextController.text = _string(data, 'context');
    _errorController.text = _string(data, 'errorText');
    _correctionController.text = _string(data, 'correction');
    _audioController.text = _string(data, 'audioUrl');
    _imageController.text = _string(data, 'imageUrl');
    _optionsController.text = _list(data, 'options').join('\n');
    _acceptedController.text = _list(
      data,
      'acceptedAnswers',
      'acceptedTranslations',
    ).join(', ');
    if (exercise.type == ExerciseType.fillBlanks) {
      final answerGroups = data['answerGroups'];
      _syncBlankAnswers(
        answerGroups: answerGroups is List
            ? answerGroups.map((group) {
                if (group is Map) {
                  final answers = group['answers'];
                  return answers is List ? answers : <dynamic>[];
                }
                return group is List ? group : <dynamic>[];
              }).toList()
            : null,
      );
    }
    _correctController.text = _list(
      data,
      'correctIndexes',
    ).map((e) => e.toString()).join(', ');
    if (_correctController.text.isEmpty) {
      final correctIndex = data['correctIndex'];
      if (correctIndex is int) {
        _correctController.text = correctIndex.toString();
      }
    }
    _pairsController.text = _pairs(data).join('\n');
    _categoriesController.text = _list(data, 'categories').join('\n');
    _itemsController.text = _classifyItems(data).join('\n');
  }

  String _string(Map<String, dynamic> data, String first, [String? second]) {
    final value = data[first] ?? (second == null ? null : data[second]);
    return value is String ? value : '';
  }

  List<dynamic> _list(
    Map<String, dynamic> data,
    String first, [
    String? second,
  ]) {
    final value = data[first] ?? (second == null ? null : data[second]);
    return value is List ? value : const [];
  }

  List<String> _pairs(Map<String, dynamic> data) {
    final value = data['pairs'];
    if (value is! List) return [];
    return value.map((pair) {
      if (pair is Map) {
        return '${pair['left'] ?? ''}|${pair['right'] ?? ''}';
      }
      return pair.toString();
    }).toList();
  }

  List<String> _classifyItems(Map<String, dynamic> data) {
    final value = data['items'];
    if (value is! List) return [];
    return value.map((item) {
      if (item is Map) {
        return '${item['text'] ?? ''}|${item['category'] ?? ''}';
      }
      return item.toString();
    }).toList();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _instructionsController.dispose();
    _explanationController.dispose();
    _promptController.dispose();
    _optionsController.dispose();
    _correctController.dispose();
    _acceptedController.dispose();
    _contextController.dispose();
    _sourceController.dispose();
    _targetController.dispose();
    _pairsController.dispose();
    _categoriesController.dispose();
    _itemsController.dispose();
    _errorController.dispose();
    _correctionController.dispose();
    _audioController.dispose();
    _imageController.dispose();
    for (final fields in _translationFields.values) {
      fields.dispose();
    }
    for (final controller in _blankAnswerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  int get _blankCount {
    return _countBlankMarkers(_sourceController.text);
  }

  int _countBlankMarkers(String text) {
    final numberedCount = RegExp(
      r'&(?:ñ)?(\d+)&',
      caseSensitive: false,
    ).allMatches(text).length;
    final withoutNumbered = text.replaceAll(
      RegExp(r'&(?:ñ)?(\d+)&', caseSensitive: false),
      '',
    );
    final standardCount = RegExp(r'\(___\)').allMatches(withoutNumbered).length;
    final withoutStandard = withoutNumbered.replaceAll(RegExp(r'\(___\)'), '');
    final legacyCount = RegExp(r'_{2,}').allMatches(withoutStandard).length;
    return numberedCount + standardCount + legacyCount;
  }

  void _syncBlankAnswers({List<List<dynamic>>? answerGroups}) {
    while (_blankAnswerControllers.length < _blankCount) {
      _blankAnswerControllers.add(TextEditingController());
      _blankAcceptsEmpty.add(false);
    }
    while (_blankAnswerControllers.length > _blankCount) {
      _blankAnswerControllers.removeLast().dispose();
      _blankAcceptsEmpty.removeLast();
    }

    if (answerGroups != null) {
      for (var index = 0; index < _blankAnswerControllers.length; index++) {
        final answers = index < answerGroups.length
            ? answerGroups[index].map((answer) => answer.toString()).toList()
            : <String>[];
        _blankAcceptsEmpty[index] = answers.contains('');
        _blankAnswerControllers[index].text = answers
            .where((answer) => answer.isNotEmpty)
            .join(', ');
      }
    }
  }

  List<String> _lines(TextEditingController controller) {
    return controller.text
        .split('\n')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }

  List<String> _commaList(TextEditingController controller) {
    return _commaSeparated(controller.text);
  }

  List<String> _commaSeparated(String text) {
    return text
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }

  List<int> _correctIndexes() {
    return _commaList(
      _correctController,
    ).map(int.tryParse).whereType<int>().toList();
  }

  List<List<String>> _blankAnswerGroups() {
    return List.generate(_blankAnswerControllers.length, (index) {
      final answers = _commaSeparated(_blankAnswerControllers[index].text);
      if (_blankAcceptsEmpty[index]) {
        return ['', ...answers];
      }
      return answers;
    });
  }

  Map<String, dynamic> _buildData() {
    switch (_selectedType) {
      case ExerciseType.singleChoice:
      case ExerciseType.multipleChoice:
      case ExerciseType.chooseForm:
        return {
          'prompt': _promptController.text.trim(),
          'options': _lines(_optionsController),
          'correctIndexes': _correctIndexes(),
        };
      case ExerciseType.fillBlanks:
        final answerGroups = _blankAnswerGroups();
        return {
          'text': _sourceController.text.trim(),
          'acceptedAnswers': answerGroups.expand((answers) => answers).toList(),
          'answerGroups': answerGroups
              .map((answers) => {'answers': answers})
              .toList(),
        };
      case ExerciseType.freeWrite:
        return {
          'prompt': _promptController.text.trim(),
          'acceptedAnswers': _commaList(_acceptedController),
        };
      case ExerciseType.orderWords:
      case ExerciseType.buildSentence:
        return {
          'words': _commaList(_optionsController),
          'correctSentence': _targetController.text.trim(),
        };
      case ExerciseType.matchElements:
        return {
          'pairs': _lines(_pairsController).map((line) {
            final parts = line.split('|');
            return {
              'left': parts.first.trim(),
              'right': parts.length > 1 ? parts[1].trim() : '',
            };
          }).toList(),
        };
      case ExerciseType.classifyElements:
        return {
          'categories': _lines(_categoriesController),
          'items': _lines(_itemsController).map((line) {
            final parts = line.split('|');
            return {
              'text': parts.first.trim(),
              'category': parts.length > 1 ? parts[1].trim() : '',
            };
          }).toList(),
        };
      case ExerciseType.translate:
        return {
          'sourceText': _sourceController.text.trim(),
          'acceptedTranslations': _commaList(_acceptedController),
        };
      case ExerciseType.findErrors:
        return {
          'sentence': _sourceController.text.trim(),
          'errorText': _errorController.text.trim(),
          'correction': _correctionController.text.trim(),
        };
      case ExerciseType.transformSentences:
        return {
          'sourceText': _sourceController.text.trim(),
          'targetText': _targetController.text.trim(),
        };
      case ExerciseType.completeFromContext:
        return {
          'context': _contextController.text.trim(),
          'prompt': _promptController.text.trim(),
          'acceptedAnswers': _commaList(_acceptedController),
        };
      case ExerciseType.listenAndRespond:
        return {
          'audioUrl': _audioController.text.trim(),
          'prompt': _promptController.text.trim(),
          'acceptedAnswers': _commaList(_acceptedController),
        };
      case ExerciseType.identifyImage:
        return {
          'imageUrl': _imageController.text.trim(),
          'prompt': _promptController.text.trim(),
          'options': _lines(_optionsController),
          'correctIndexes': _correctIndexes(),
        };
      case ExerciseType.pronunciation:
        return {
          'textToPronounce': _sourceController.text.trim(),
          'audioUrl': _audioController.text.trim(),
        };
    }
  }

  bool _validateData(Map<String, dynamic> data) {
    switch (_selectedType) {
      case ExerciseType.singleChoice:
      case ExerciseType.multipleChoice:
      case ExerciseType.chooseForm:
      case ExerciseType.identifyImage:
        return (data['prompt'] as String).isNotEmpty &&
            (data['options'] as List).length >= 2 &&
            (data['correctIndexes'] as List).isNotEmpty;
      case ExerciseType.fillBlanks:
        final text = data['text'] as String;
        final blankCount = _countBlankMarkers(text);
        final answerGroups = data['answerGroups'] as List;
        return text.isNotEmpty &&
            blankCount > 0 &&
            answerGroups.length == blankCount &&
            answerGroups.every((group) {
              if (group is! Map) return false;
              final answers = group['answers'];
              return answers is List && answers.isNotEmpty;
            });
      case ExerciseType.translate:
        return (data['text'] as String? ?? data['sourceText'] as String? ?? '')
                .isNotEmpty &&
            (data['acceptedAnswers'] as List? ??
                        data['acceptedTranslations'] as List?)
                    ?.isNotEmpty ==
                true;
      case ExerciseType.freeWrite:
      case ExerciseType.completeFromContext:
      case ExerciseType.listenAndRespond:
        return (data['prompt'] as String).isNotEmpty &&
            (data['acceptedAnswers'] as List).isNotEmpty;
      case ExerciseType.orderWords:
      case ExerciseType.buildSentence:
        return (data['words'] as List).isNotEmpty &&
            (data['correctSentence'] as String).isNotEmpty;
      case ExerciseType.matchElements:
        return (data['pairs'] as List).isNotEmpty;
      case ExerciseType.classifyElements:
        return (data['categories'] as List).isNotEmpty &&
            (data['items'] as List).isNotEmpty;
      case ExerciseType.findErrors:
        return (data['sentence'] as String).isNotEmpty &&
            (data['errorText'] as String).isNotEmpty &&
            (data['correction'] as String).isNotEmpty;
      case ExerciseType.transformSentences:
        return (data['sourceText'] as String).isNotEmpty &&
            (data['targetText'] as String).isNotEmpty;
      case ExerciseType.pronunciation:
        return (data['textToPronounce'] as String).isNotEmpty;
    }
  }

  String? _fillBlanksValidationError(Map<String, dynamic> data) {
    final text = data['text'] as String;
    if (text.isEmpty) return 'Escribe la frase o el texto breve.';

    final blankCount = _countBlankMarkers(text);
    if (blankCount == 0) {
      return 'Añade al menos un hueco con &ñ1&.';
    }

    final answerGroups = data['answerGroups'];
    if (answerGroups is! List || answerGroups.length != blankCount) {
      return 'Hay $blankCount huecos. Completa la respuesta de cada uno.';
    }

    for (var index = 0; index < answerGroups.length; index++) {
      final group = answerGroups[index];
      if (group is! Map) {
        return 'Completa la respuesta del hueco ${index + 1}.';
      }
      final answers = group['answers'];
      if (answers is! List || answers.isEmpty) {
        return 'Completa la respuesta del hueco ${index + 1} '
            'o activa "Aceptar que quede vacío".';
      }
    }
    return null;
  }

  Future<void> _save() async {
    final instructions = _instructionsController.text.trim();
    if (instructions.isEmpty) {
      _showError('Las instrucciones son obligatorias');
      return;
    }

    final data = _buildData();
    final validationError = _selectedType == ExerciseType.fillBlanks
        ? _fillBlanksValidationError(data)
        : (_validateData(data)
              ? null
              : 'Completa todos los campos obligatorios de esta plantilla');
    if (validationError != null) {
      _showError(validationError);
      return;
    }

    setState(() => _isSaving = true);
    final exercise = Exercise(
      id:
          widget.exerciseId ??
          'exercise-${DateTime.now().millisecondsSinceEpoch}',
      type: _selectedType,
      title: _titleController.text.trim().isEmpty
          ? null
          : _titleController.text.trim(),
      instructions: instructions,
      difficulty: _difficulty,
      data: data,
      explanation: _explanationController.text.trim().isEmpty
          ? null
          : _explanationController.text.trim(),
      translations: _buildTranslations(),
    );
    widget.onSave(exercise);
    if (mounted) setState(() => _isSaving = false);
  }

  Map<String, Map<String, dynamic>> _buildTranslations() {
    final translations = <String, Map<String, dynamic>>{};
    for (final entry in _translationFields.entries) {
      final fields = entry.value;
      if (fields.isEmpty) continue;
      final data = _buildTranslationData(fields);
      translations[entry.key] = {
        if (fields.title.text.trim().isNotEmpty)
          'title': fields.title.text.trim(),
        if (fields.instructions.text.trim().isNotEmpty)
          'instructions': fields.instructions.text.trim(),
        if (fields.explanation.text.trim().isNotEmpty)
          'explanation': fields.explanation.text.trim(),
        if (data.isNotEmpty) 'data': data,
      };
    }
    return translations;
  }

  Map<String, dynamic> _buildTranslationData(_TranslationFields fields) {
    final primary = fields.primary.text.trim();
    final secondary = fields.secondary.text.trim();
    final options = _lineSeparated(fields.options.text);
    switch (_selectedType) {
      case ExerciseType.fillBlanks:
        return primary.isEmpty ? {} : {'text': primary};
      case ExerciseType.singleChoice:
      case ExerciseType.multipleChoice:
      case ExerciseType.chooseForm:
      case ExerciseType.identifyImage:
        return {
          if (primary.isNotEmpty) 'prompt': primary,
          if (options.isNotEmpty) 'options': options,
        };
      case ExerciseType.freeWrite:
      case ExerciseType.completeFromContext:
      case ExerciseType.listenAndRespond:
        return primary.isEmpty ? {} : {'prompt': primary};
      case ExerciseType.orderWords:
      case ExerciseType.buildSentence:
        return primary.isEmpty ? {} : {'correctSentence': primary};
      case ExerciseType.translate:
        return primary.isEmpty ? {} : {'sourceText': primary};
      case ExerciseType.findErrors:
        return {
          if (primary.isNotEmpty) 'sentence': primary,
          if (secondary.isNotEmpty) 'correction': secondary,
        };
      case ExerciseType.transformSentences:
        return {
          if (primary.isNotEmpty) 'sourceText': primary,
          if (secondary.isNotEmpty) 'targetText': secondary,
        };
      case ExerciseType.pronunciation:
        return primary.isEmpty ? {} : {'textToPronounce': primary};
      case ExerciseType.matchElements:
      case ExerciseType.classifyElements:
        return primary.isEmpty ? {} : {'text': primary};
    }
  }

  List<String> _lineSeparated(String text) {
    return text
        .split('\n')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_selectedType.icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.exerciseId == null
                        ? 'Nuevo ejercicio'
                        : 'Editar ejercicio',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: widget.onDelete,
                  tooltip: 'Eliminar ejercicio',
                ),
              ],
            ),
            const Divider(),
            Card(
              child: ListTile(
                leading: const Icon(Icons.category),
                title: const Text('Tipo de ejercicio'),
                subtitle: Text(_selectedType.label),
                trailing: const Icon(Icons.chevron_right),
                onTap: _selectType,
              ),
            ),
            const SizedBox(height: 12),
            _field(_titleController, 'Título (opcional)'),
            const SizedBox(height: 12),
            _field(
              _instructionsController,
              'Instrucciones',
              maxLines: 2,
              hint: 'Ejemplo: selecciona la respuesta correcta',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExerciseDifficulty>(
              initialValue: _difficulty,
              decoration: const InputDecoration(
                labelText: 'Dificultad',
                border: OutlineInputBorder(),
              ),
              items: ExerciseDifficulty.values
                  .map(
                    (difficulty) => DropdownMenuItem(
                      value: difficulty,
                      child: Text(difficulty.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _difficulty = value);
              },
            ),
            const SizedBox(height: 12),
            _field(
              _explanationController,
              'Explicación de la solución (opcional)',
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _buildTranslationSection(theme),
            const SizedBox(height: 16),
            Text(
              'Contenido del ejercicio',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _buildTemplate(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _isSaving ? null : _save,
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
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTranslationSection(ThemeData theme) {
    final fields = _translationFields[_translationLanguage]!;
    final languageName = _translationLanguage == 'en' ? 'Inglés' : 'Ruso';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Traducción para alumnos',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Opcional. Las respuestas correctas y la dificultad no se traducen.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _translationLanguage,
              decoration: const InputDecoration(
                labelText: 'Idioma',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'en', child: Text('Inglés')),
                DropdownMenuItem(value: 'ru', child: Text('Ruso')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _translationLanguage = value);
                }
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Contenido en $languageName',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            _field(fields.title, 'Título traducido'),
            const SizedBox(height: 8),
            _field(
              fields.instructions,
              'Instrucciones traducidas',
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            _field(fields.explanation, 'Explicación traducida', maxLines: 3),
            const SizedBox(height: 8),
            _field(fields.primary, _translationPrimaryLabel(), maxLines: 4),
            if (_translationUsesSecondary()) ...[
              const SizedBox(height: 8),
              _field(
                fields.secondary,
                _translationSecondaryLabel(),
                maxLines: 3,
              ),
            ],
            if (_translationUsesOptions()) ...[
              const SizedBox(height: 8),
              _field(
                fields.options,
                'Opciones traducidas (una por línea)',
                maxLines: 5,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _translationPrimaryLabel() {
    switch (_selectedType) {
      case ExerciseType.fillBlanks:
        return 'Texto traducido con &ñ1&';
      case ExerciseType.singleChoice:
      case ExerciseType.multipleChoice:
      case ExerciseType.chooseForm:
      case ExerciseType.identifyImage:
        return 'Enunciado traducido';
      case ExerciseType.freeWrite:
      case ExerciseType.completeFromContext:
      case ExerciseType.listenAndRespond:
        return 'Pregunta traducida';
      case ExerciseType.orderWords:
      case ExerciseType.buildSentence:
        return 'Frase correcta traducida';
      case ExerciseType.translate:
        return 'Texto original traducido';
      case ExerciseType.findErrors:
        return 'Frase traducida';
      case ExerciseType.transformSentences:
        return 'Frase original traducida';
      case ExerciseType.pronunciation:
        return 'Texto a pronunciar traducido';
      case ExerciseType.matchElements:
      case ExerciseType.classifyElements:
        return 'Contenido traducido';
    }
  }

  String _translationSecondaryLabel() {
    return _selectedType == ExerciseType.findErrors
        ? 'Corrección traducida'
        : 'Frase transformada traducida';
  }

  bool _translationUsesSecondary() {
    return _selectedType == ExerciseType.findErrors ||
        _selectedType == ExerciseType.transformSentences;
  }

  bool _translationUsesOptions() {
    return _selectedType == ExerciseType.singleChoice ||
        _selectedType == ExerciseType.multipleChoice ||
        _selectedType == ExerciseType.chooseForm ||
        _selectedType == ExerciseType.identifyImage;
  }

  Future<void> _selectType() async {
    final type = await showModalBottomSheet<ExerciseType>(
      context: context,
      builder: (_) => ExerciseModelSelect(
        onSelected: (selected) => Navigator.pop(context, selected),
      ),
    );
    if (type != null) setState(() => _selectedType = type);
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    String? helperText,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildTemplate() {
    switch (_selectedType) {
      case ExerciseType.singleChoice:
      case ExerciseType.multipleChoice:
      case ExerciseType.chooseForm:
        return _choiceTemplate();
      case ExerciseType.fillBlanks:
        return _fillBlanksTemplate();
      case ExerciseType.freeWrite:
        return Column(
          children: [
            _field(
              _promptController,
              'Pregunta o respuesta esperada',
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            _field(
              _acceptedController,
              'Respuestas aceptadas (separadas por coma)',
            ),
          ],
        );
      case ExerciseType.orderWords:
      case ExerciseType.buildSentence:
        return Column(
          children: [
            _field(
              _optionsController,
              'Palabras en el orden correcto (separadas por coma)',
            ),
            const SizedBox(height: 8),
            _field(_targetController, 'Frase correcta'),
          ],
        );
      case ExerciseType.matchElements:
        return _field(
          _pairsController,
          'Pares: izquierda|derecha, uno por línea',
          hint: 'gato|el\nflor|la',
          maxLines: 5,
        );
      case ExerciseType.classifyElements:
        return Column(
          children: [
            _field(
              _categoriesController,
              'Categorías (una por línea)',
              maxLines: 4,
            ),
            const SizedBox(height: 8),
            _field(
              _itemsController,
              'Elementos: texto|categoría, uno por línea',
              maxLines: 5,
            ),
          ],
        );
      case ExerciseType.translate:
        return Column(
          children: [
            _field(_sourceController, 'Texto original', maxLines: 3),
            const SizedBox(height: 8),
            _field(
              _acceptedController,
              'Traducciones aceptadas (separadas por coma)',
              maxLines: 3,
            ),
          ],
        );
      case ExerciseType.findErrors:
        return Column(
          children: [
            _field(_sourceController, 'Frase con error', maxLines: 3),
            const SizedBox(height: 8),
            _field(_errorController, 'Parte incorrecta'),
            const SizedBox(height: 8),
            _field(_correctionController, 'Corrección'),
          ],
        );
      case ExerciseType.transformSentences:
        return Column(
          children: [
            _field(_sourceController, 'Frase original', maxLines: 3),
            const SizedBox(height: 8),
            _field(_targetController, 'Frase transformada', maxLines: 3),
          ],
        );
      case ExerciseType.completeFromContext:
        return Column(
          children: [
            _field(_contextController, 'Contexto', maxLines: 4),
            const SizedBox(height: 8),
            _field(_promptController, 'Pregunta o hueco', maxLines: 2),
            const SizedBox(height: 8),
            _field(
              _acceptedController,
              'Respuestas aceptadas (separadas por coma)',
            ),
          ],
        );
      case ExerciseType.listenAndRespond:
        return Column(
          children: [
            _field(_audioController, 'URL del audio'),
            const SizedBox(height: 8),
            _field(_promptController, 'Pregunta', maxLines: 2),
            const SizedBox(height: 8),
            _field(
              _acceptedController,
              'Respuestas aceptadas (separadas por coma)',
            ),
          ],
        );
      case ExerciseType.identifyImage:
        return Column(
          children: [
            _field(_imageController, 'URL de la imagen'),
            const SizedBox(height: 8),
            _choiceTemplate(),
          ],
        );
      case ExerciseType.pronunciation:
        return Column(
          children: [
            _field(_sourceController, 'Texto a pronunciar', maxLines: 3),
            const SizedBox(height: 8),
            _field(_audioController, 'URL de referencia (opcional)'),
          ],
        );
    }
  }

  Widget _fillBlanksTemplate() {
    final blankCount = _blankCount;
    if (_blankAnswerControllers.length != blankCount) {
      _syncBlankAnswers();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(
          _sourceController,
          'Frase suelta o texto breve',
          hint: 'Ejemplo: Madrid &ñ1& la capital de España.',
          helperText:
              'Usa &ñ1&, &ñ2&… para numerar huecos. También se acepta (___).',
          maxLines: 5,
          onChanged: (_) {
            setState(() => _syncBlankAnswers());
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _insertBlankMarker,
            icon: const Icon(Icons.add),
            label: const Text('Insertar hueco numerado'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          blankCount == 0
              ? 'Añade &ñ1& o pulsa el botón para crear un hueco.'
              : '$blankCount hueco${blankCount == 1 ? '' : 's'} encontrado${blankCount == 1 ? '' : 's'}.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        if (blankCount > 0)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              blankCount,
              (index) => Chip(
                avatar: CircleAvatar(child: Text('${index + 1}')),
                label: Text('Hueco ${index + 1}'),
              ),
            ),
          ),
        if (blankCount > 0) const SizedBox(height: 8),
        for (var index = 0; index < blankCount; index++) ...[
          Divider(color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 8),
          Text(
            'Opciones del hueco ${index + 1}',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _blankAnswerControllers[index],
            decoration: InputDecoration(
              labelText: 'Respuesta correcta del hueco ${index + 1}',
              hintText: 'Escribe alternativas separadas por coma',
              helperText: 'Ejemplo: fui, Fui',
              border: const OutlineInputBorder(),
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _blankAcceptsEmpty[index],
            onChanged: (value) {
              setState(() => _blankAcceptsEmpty[index] = value ?? false);
            },
            title: Text('Aceptar que el hueco ${index + 1} quede vacío'),
          ),
          Divider(color: Theme.of(context).colorScheme.outlineVariant),
        ],
      ],
    );
  }

  void _insertBlankMarker() {
    final current = _sourceController.text;
    final selection = _sourceController.selection;
    final start = selection.isValid ? selection.start : current.length;
    final end = selection.isValid ? selection.end : current.length;
    final marker = '&ñ${_nextBlankNumber()}&';
    final updated = current.replaceRange(start, end, marker);
    _sourceController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + marker.length),
    );
    setState(() => _syncBlankAnswers());
  }

  int _nextBlankNumber() {
    final usedNumbers = RegExp(r'&(?:ñ)?(\d+)&', caseSensitive: false)
        .allMatches(_sourceController.text)
        .map((match) {
          return int.tryParse(match.group(1) ?? '') ?? 0;
        })
        .toSet();
    var number = 1;
    while (usedNumbers.contains(number)) {
      number++;
    }
    return number;
  }

  Widget _choiceTemplate() {
    return Column(
      children: [
        _field(_promptController, 'Enunciado', maxLines: 3),
        const SizedBox(height: 8),
        _field(
          _optionsController,
          'Opciones (una por línea)',
          hint: 'La\nEl\nLos',
          maxLines: 5,
        ),
        const SizedBox(height: 8),
        _field(
          _correctController,
          'Índice(s) correcto(s), separados por coma',
          hint: '0 o 0, 2',
        ),
      ],
    );
  }
}

class _TranslationFields {
  final TextEditingController title = TextEditingController();
  final TextEditingController instructions = TextEditingController();
  final TextEditingController explanation = TextEditingController();
  final TextEditingController primary = TextEditingController();
  final TextEditingController secondary = TextEditingController();
  final TextEditingController options = TextEditingController();

  bool get isEmpty =>
      title.text.trim().isEmpty &&
      instructions.text.trim().isEmpty &&
      explanation.text.trim().isEmpty &&
      primary.text.trim().isEmpty &&
      secondary.text.trim().isEmpty &&
      options.text.trim().isEmpty;

  void dispose() {
    title.dispose();
    instructions.dispose();
    explanation.dispose();
    primary.dispose();
    secondary.dispose();
    options.dispose();
  }
}
