import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbos_app/features/courses/firebase_exercises_screen.dart';
import 'package:verbos_app/features/courses/models/exercise.dart';
import 'package:verbos_app/features/courses/models/exercise_group.dart';
import 'package:verbos_app/features/courses/models/exercise_type.dart';
import 'package:verbos_app/features/courses/models/unit.dart';

void main() {
  testWidgets('Firebase exercise opens and checks fill blanks', (
    WidgetTester tester,
  ) async {
    final unit = Unit(
      id: 'unit-1',
      name: 'Unidad',
      courseId: 'course-1',
      exerciseGroups: [
        ExerciseGroup(
          id: 'group-1',
          title: 'Grupo',
          exerciseIds: ['exercise-1'],
        ),
      ],
      exercises: [
        Exercise(
          id: 'exercise-1',
          type: ExerciseType.fillBlanks,
          title: 'Completa',
          instructions: 'Completa la frase',
          data: {
            'text': 'Madrid &ñ1& la capital.\nLa ciudad es grande.',
            'answerGroups': [
              {
                'answers': ['es', 'Es'],
              },
            ],
          },
          translations: {
            'en': {
              'title': 'Complete',
              'instructions': 'Complete the sentence',
              'data': {'text': 'Madrid &ñ1& the capital.\nThe city is big.'},
            },
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FirebaseExercisesScreen(unit: unit, languageCode: 'en'),
      ),
    );

    await tester.tap(find.text('Complete'));
    await tester.pumpAndSettle();

    expect(find.text('Complete the sentence'), findsOneWidget);
    expect(find.text('The city is big.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'es');
    await tester.tap(find.text('Comprobar'));
    await tester.pump();

    expect(find.text('Correcto'), findsOneWidget);
  });

  testWidgets('Incorrect answer reveals answers and can continue', (
    WidgetTester tester,
  ) async {
    final unit = Unit(
      id: 'unit-1',
      name: 'Unidad',
      courseId: 'course-1',
      exerciseGroups: [
        ExerciseGroup(
          id: 'group-1',
          title: 'Grupo',
          exerciseIds: ['exercise-1', 'exercise-2'],
        ),
      ],
      exercises: [
        Exercise(
          id: 'exercise-1',
          type: ExerciseType.fillBlanks,
          title: 'Primero',
          instructions: 'Completa',
          data: {
            'text': 'Madrid &ñ1& la capital.',
            'answerGroups': [
              {
                'answers': ['es'],
              },
            ],
          },
        ),
        Exercise(
          id: 'exercise-2',
          type: ExerciseType.fillBlanks,
          title: 'Segundo',
          instructions: 'Completa',
          data: {
            'text': 'El perro &ñ1& grande.',
            'answerGroups': [
              {
                'answers': ['es'],
              },
            ],
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FirebaseExercisesScreen(unit: unit, languageCode: 'es'),
      ),
    );

    await tester.tap(find.text('Primero'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'mal');
    await tester.tap(find.text('Comprobar'));
    await tester.pump();

    expect(find.text('Incorrecto. Revisa las respuestas correctas.'), findsOne);
    await tester.tap(find.text('Ver respuestas correctas'));
    await tester.pump();
    expect(find.text('1. es'), findsOneWidget);

    await tester.tap(find.text('Siguiente ejercicio'));
    await tester.pumpAndSettle();
    expect(find.text('Segundo'), findsOneWidget);
  });

  testWidgets('Changing language preserves exercise answers', (
    WidgetTester tester,
  ) async {
    final unit = Unit(
      id: 'unit-1',
      name: 'Unidad',
      courseId: 'course-1',
      exerciseGroups: [
        ExerciseGroup(
          id: 'group-1',
          title: 'Grupo',
          exerciseIds: ['exercise-1'],
        ),
      ],
      exercises: [
        Exercise(
          id: 'exercise-1',
          type: ExerciseType.fillBlanks,
          title: 'Completa',
          instructions: 'Completa',
          data: {
            'text': 'Madrid &ñ1& la capital.',
            'answerGroups': [
              {
                'answers': ['es'],
              },
            ],
          },
          translations: {
            'en': {
              'title': 'Complete',
              'instructions': 'Complete',
              'data': {'text': 'Madrid &ñ1& the capital.'},
            },
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FirebaseExercisesScreen(unit: unit, languageCode: 'es'),
      ),
    );

    await tester.tap(find.text('Completa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'es');

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Complete'), findsWidgets);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'es',
    );
  });

  testWidgets('Blank field height extends one quarter above and below text', (
    WidgetTester tester,
  ) async {
    final unit = Unit(
      id: 'unit-1',
      name: 'Unidad',
      courseId: 'course-1',
      exerciseGroups: [
        ExerciseGroup(
          id: 'group-1',
          title: 'Grupo',
          exerciseIds: ['exercise-1'],
        ),
      ],
      exercises: [
        Exercise(
          id: 'exercise-1',
          type: ExerciseType.fillBlanks,
          title: 'Completa',
          instructions: 'Completa',
          data: {
            'text': 'Madrid &ñ1& la capital.',
            'answerGroups': [
              {
                'answers': ['es'],
              },
            ],
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: FirebaseExercisesScreen(unit: unit, languageCode: 'es'),
      ),
    );

    await tester.tap(find.text('Completa'));
    await tester.pumpAndSettle();

    final textHeight = tester.getSize(find.textContaining('Madrid')).height;
    final fieldHeight = tester.getSize(find.byType(TextField)).height;

    expect(fieldHeight, closeTo(textHeight * 1.5, 1));
  });
}
