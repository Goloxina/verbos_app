import 'package:flutter/material.dart';

import 'models/exercise.dart';
import 'models/exercise_type.dart';
import 'models/lesson_language.dart';
import 'models/unit.dart';

class FirebaseExercisesScreen extends StatefulWidget {
  final Unit unit;
  final String languageCode;

  const FirebaseExercisesScreen({
    super.key,
    required this.unit,
    required this.languageCode,
  });

  @override
  State<FirebaseExercisesScreen> createState() =>
      _FirebaseExercisesScreenState();
}

class _FirebaseExercisesScreenState extends State<FirebaseExercisesScreen> {
  late String _languageCode;

  @override
  void initState() {
    super.initState();
    _languageCode = widget.languageCode;
  }

  @override
  Widget build(BuildContext context) {
    final exercises = widget.unit.exerciseGroups
        .expand((group) => group.exerciseIds)
        .map(
          (exerciseId) => widget.unit.exercises
              .where((exercise) => exercise.id == exerciseId)
              .firstOrNull,
        )
        .whereType<Exercise>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Ejercicios · ${widget.unit.name}'),
        actions: [_languageMenu()],
      ),
      body: exercises.isEmpty
          ? const Center(child: Text('No hay ejercicios disponibles.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: exercises.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final exercise = exercises[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.quiz_outlined),
                    title: Text(
                      exercise.titleFor(_languageCode).isNotEmpty
                          ? exercise.titleFor(_languageCode)
                          : exercise.instructionsFor(_languageCode).isNotEmpty
                          ? exercise.instructionsFor(_languageCode)
                          : exercise.type.label,
                    ),
                    subtitle: Text(exercise.type.label),
                    trailing: const Icon(Icons.play_arrow),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _ExercisePlayerScreen(
                            exercise: exercise,
                            languageCode: _languageCode,
                            exercises: exercises,
                            exerciseIndex: index,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  PopupMenuButton<String> _languageMenu() {
    return PopupMenuButton<String>(
      tooltip: 'Idioma de los ejercicios',
      icon: const Icon(Icons.language),
      initialValue: _languageCode,
      onSelected: (languageCode) {
        setState(() => _languageCode = languageCode);
      },
      itemBuilder: (_) => LanguageCode.values
          .map(
            (language) => PopupMenuItem(
              value: language.code,
              child: Text(language.label),
            ),
          )
          .toList(),
    );
  }
}

class _ExercisePlayerScreen extends StatefulWidget {
  final Exercise exercise;
  final String languageCode;
  final List<Exercise> exercises;
  final int exerciseIndex;

  const _ExercisePlayerScreen({
    required this.exercise,
    required this.languageCode,
    required this.exercises,
    required this.exerciseIndex,
  });

  @override
  State<_ExercisePlayerScreen> createState() => _ExercisePlayerScreenState();
}

class _ExercisePlayerScreenState extends State<_ExercisePlayerScreen> {
  List<TextEditingController> _answers = [];
  late String _languageCode;
  String? _feedback;
  bool _isCorrect = false;
  bool _answered = false;
  bool _showAnswers = false;
  List<bool?> _fieldResults = [];

  @override
  void initState() {
    super.initState();
    _languageCode = widget.languageCode;
    _resetAnswers();
  }

  int get _blankCount {
    final text =
        widget.exercise.dataFor(_languageCode)['text'] as String? ?? '';
    final numbered = RegExp(
      r'&(?:ñ)?(\d+)&',
      caseSensitive: false,
    ).allMatches(text).length;
    final withoutNumbered = text.replaceAll(
      RegExp(r'&(?:ñ)?(\d+)&', caseSensitive: false),
      '',
    );
    final standard = RegExp(r'\(___\)').allMatches(withoutNumbered).length;
    final withoutStandard = withoutNumbered.replaceAll(RegExp(r'\(___\)'), '');
    final legacy = RegExp(r'_{2,}').allMatches(withoutStandard).length;
    return numbered + standard + legacy;
  }

  void _resetAnswers() {
    for (final controller in _answers) {
      controller.dispose();
    }
    _answers = List.generate(_blankCount, (_) => TextEditingController());
    _fieldResults = List.filled(_blankCount, null);
    _feedback = null;
    _isCorrect = false;
    _answered = false;
    _showAnswers = false;
  }

  void _changeLanguage(String languageCode) {
    final previousAnswers = _answers
        .map((controller) => controller.text)
        .toList();
    final previousResults = List<bool?>.from(_fieldResults);

    setState(() {
      _languageCode = languageCode;
      for (final controller in _answers) {
        controller.dispose();
      }
      final newCount = _blankCount;
      _answers = List.generate(
        newCount,
        (index) => TextEditingController(
          text: index < previousAnswers.length ? previousAnswers[index] : '',
        ),
      );
      _fieldResults = List.generate(
        newCount,
        (index) =>
            index < previousResults.length ? previousResults[index] : null,
      );
    });
  }

  @override
  void dispose() {
    for (final controller in _answers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _checkAnswer() {
    final groups = widget.exercise.dataFor(_languageCode)['answerGroups'];
    if (groups is! List || groups.length != _answers.length) {
      setState(() => _feedback = 'Este ejercicio no tiene respuestas válidas.');
      return;
    }

    var correct = true;
    _fieldResults = [];
    for (var index = 0; index < _answers.length; index++) {
      final answer = _answers[index].text.trim();
      final accepted = _acceptedAnswers(groups[index]);
      final fieldCorrect = accepted.contains(answer);
      _fieldResults.add(fieldCorrect);
      if (!fieldCorrect) correct = false;
    }

    setState(() {
      _isCorrect = correct;
      _answered = true;
      _feedback = correct
          ? 'Correcto'
          : 'Incorrecto. Revisa las respuestas correctas.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    final theme = Theme.of(context);

    if (exercise.type != ExerciseType.fillBlanks) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            exercise.titleFor(_languageCode).isNotEmpty
                ? exercise.titleFor(_languageCode)
                : exercise.type.label,
          ),
          actions: [_languageMenu()],
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Este tipo de ejercicio todavía no tiene reproductor.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final data = exercise.dataFor(_languageCode);
    final text = data['text'] as String? ?? '';
    final parts = text.split(
      RegExp(r'&(?:ñ)?(\d+)&|\(___\)|_{2,}', caseSensitive: false),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          exercise.titleFor(_languageCode).isNotEmpty
              ? exercise.titleFor(_languageCode)
              : 'Completar huecos',
        ),
        actions: [_languageMenu()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exercise.instructionsFor(_languageCode),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            _buildTextAndInputs(parts),
            const SizedBox(height: 24),
            if (!_answered)
              FilledButton(
                onPressed: _checkAnswer,
                child: const Text('Comprobar'),
              ),
            if (_feedback != null) ...[
              const SizedBox(height: 16),
              Text(
                _feedback!,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: _isCorrect ? Colors.green : theme.colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if ((_isCorrect || _showAnswers) &&
                  exercise.explanationFor(_languageCode).isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  exercise.explanationFor(_languageCode),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              if (!_isCorrect && !_showAnswers)
                OutlinedButton(
                  onPressed: () => setState(() => _showAnswers = true),
                  child: const Text('Ver respuestas correctas'),
                ),
              if (_showAnswers) _buildAnswers(exercise),
              if (_isCorrect || _showAnswers)
                FilledButton(
                  onPressed: _nextExercise,
                  child: Text(
                    widget.exerciseIndex + 1 < widget.exercises.length
                        ? 'Siguiente ejercicio'
                        : 'Terminar',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  PopupMenuButton<String> _languageMenu() {
    return PopupMenuButton<String>(
      tooltip: 'Idioma del ejercicio',
      icon: const Icon(Icons.language),
      initialValue: _languageCode,
      onSelected: (languageCode) {
        _changeLanguage(languageCode);
      },
      itemBuilder: (_) => LanguageCode.values
          .map(
            (language) => PopupMenuItem(
              value: language.code,
              child: Text(language.label),
            ),
          )
          .toList(),
    );
  }

  void _nextExercise() {
    final nextIndex = widget.exerciseIndex + 1;
    if (nextIndex >= widget.exercises.length) {
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => _ExercisePlayerScreen(
          exercise: widget.exercises[nextIndex],
          languageCode: _languageCode,
          exercises: widget.exercises,
          exerciseIndex: nextIndex,
        ),
      ),
    );
  }

  Widget _buildAnswers(Exercise exercise) {
    final groups = exercise.dataFor(_languageCode)['answerGroups'] as List?;
    if (groups == null) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Respuestas correctas',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (var index = 0; index < groups.length; index++)
              Text(
                '${index + 1}. ${_acceptedAnswers(groups[index]).map((answer) {
                  return answer.isEmpty ? '(vacío)' : answer;
                }).join(", ")}',
              ),
          ],
        ),
      ),
    );
  }

  List<String> _acceptedAnswers(dynamic group) {
    final values = group is Map ? group['answers'] : group;
    if (values is! List) return [];
    return values.map((value) => value.toString()).toList();
  }

  Widget _buildTextAndInputs(List<String> parts) {
    final rows = <Widget>[];
    var currentRow = <Widget>[];

    for (var index = 0; index < parts.length; index++) {
      final lines = parts[index].split('\n');
      for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
        if (lines[lineIndex].isNotEmpty) {
          currentRow.add(
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(lines[lineIndex]),
            ),
          );
        }
        if (lineIndex < lines.length - 1) {
          if (currentRow.isNotEmpty) {
            rows.add(Wrap(children: currentRow));
          }
          currentRow = [];
        }
      }
      if (index < _answers.length) {
        currentRow.add(_answerField(index));
      }
    }
    if (currentRow.isNotEmpty) {
      rows.add(Wrap(children: currentRow));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          rows[index],
          if (index < rows.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _answerField(int index) {
    final result = index < _fieldResults.length ? _fieldResults[index] : null;
    final color = result == null
        ? null
        : result
        ? Colors.green
        : Colors.red;
    final textStyle =
        Theme.of(context).textTheme.bodyMedium ?? const TextStyle(fontSize: 16);
    final textPainter = TextPainter(
      text: TextSpan(text: 'Ag', style: textStyle),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final textHeight = textPainter.height;
    final fieldHeight = textHeight * 1.5;

    return Container(
      height: fieldHeight,
      width: 110,
      alignment: Alignment.center,
      child: TextField(
        controller: _answers[index],
        enabled: !_answered,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: 'Respuesta',
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 0,
          ),
          border: const OutlineInputBorder(),
          constraints: BoxConstraints(
            minHeight: fieldHeight,
            maxHeight: fieldHeight,
          ),
          filled: color != null,
          fillColor: color?.withValues(alpha: 0.12),
          suffixIcon: result == null
              ? null
              : Icon(
                  result ? Icons.check_circle : Icons.cancel,
                  color: color,
                  size: 18,
                ),
        ),
      ),
    );
  }
}
