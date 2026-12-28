import 'package:flutter_test/flutter_test.dart';
import 'package:verbos_app/features/courses/models/exercise.dart';
import 'package:verbos_app/features/courses/models/exercise_difficulty.dart';
import 'package:verbos_app/features/courses/models/exercise_type.dart';
import 'package:verbos_app/features/courses/models/unit.dart';

void main() {
  test('Unit preserves exercise data through JSON', () {
    final unit = Unit(
      id: 'unit-1',
      name: 'Unidad',
      courseId: 'course-1',
      exercises: [
        Exercise(
          id: 'exercise-1',
          type: ExerciseType.singleChoice,
          instructions: 'Elige',
          data: {
            'prompt': '¿Cuál?',
            'options': ['A', 'B'],
            'correctIndexes': [1],
          },
        ),
      ],
    );

    final restored = Unit.fromJson(unit.toJson());

    expect(restored.exercises, hasLength(1));
    expect(restored.exercises.first.id, 'exercise-1');
    expect(restored.exercises.first.type, ExerciseType.singleChoice);
    expect(restored.exercises.first.data['correctIndexes'], [1]);
  });

  test('Fill blanks preserve answer groups and Spanish labels', () {
    final exercise = Exercise(
      id: 'exercise-fill',
      type: ExerciseType.fillBlanks,
      instructions: 'Completa',
      difficulty: ExerciseDifficulty.medium,
      data: {
        'text': 'Ayer ___ al cine y luego ___ a casa.',
        'acceptedAnswers': ['fui', 'Fui', 'regresé', 'Regresé'],
        'answerGroups': [
          {
            'answers': ['fui', 'Fui'],
          },
          {
            'answers': ['regresé', 'Regresé'],
          },
        ],
      },
    );

    final restored = Exercise.fromJson(exercise.toJson());

    expect(restored.difficulty.label, 'Medio');
    expect(restored.data['answerGroups'], [
      {
        'answers': ['fui', 'Fui'],
      },
      {
        'answers': ['regresé', 'Regresé'],
      },
    ]);
  });

  test('Exercise translations affect only student-visible text', () {
    final exercise = Exercise(
      id: 'exercise-translation',
      type: ExerciseType.fillBlanks,
      instructions: 'Completa',
      explanation: 'Explicación',
      data: {
        'text': 'Madrid (___) la capital.',
        'answerGroups': [
          {
            'answers': ['es', 'Es'],
          },
        ],
      },
      translations: {
        'en': {
          'instructions': 'Complete',
          'explanation': 'Explanation',
          'data': {'text': 'Madrid (___) the capital.'},
        },
      },
    );

    final restored = Exercise.fromJson(exercise.toJson());

    expect(restored.instructionsFor('en'), 'Complete');
    expect(restored.explanationFor('en'), 'Explanation');
    expect(restored.dataFor('en')['text'], 'Madrid (___) the capital.');
    expect(restored.dataFor('en')['answerGroups'], [
      {
        'answers': ['es', 'Es'],
      },
    ]);
  });
}
