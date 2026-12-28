import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbos_app/features/courses/admin/exercise_editor.dart';
import 'package:verbos_app/features/courses/models/exercise.dart';

void main() {
  testWidgets('Fill blanks editor recognizes standard blank marker', (
    WidgetTester tester,
  ) async {
    Exercise? saved;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExerciseEditor(
            unitId: 'unit-1',
            groupId: 'group-1',
            onSave: (exercise) => saved = exercise,
            onDelete: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tipo de ejercicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completar huecos').last);
    await tester.pumpAndSettle();

    await _enterText(tester, 'Instrucciones', 'Completa la frase');
    await _enterText(
      tester,
      'Frase suelta o texto breve',
      'Madrid (___) la capital de España.',
    );
    await _enterText(tester, 'Respuesta correcta del hueco 1', 'es, Es');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(saved, isNotNull);
    expect(saved!.data['text'], 'Madrid (___) la capital de España.');
    expect(saved!.data['answerGroups'], [
      {
        'answers': ['es', 'Es'],
      },
    ]);
  });

  testWidgets('Fill blanks editor allows an empty answer', (
    WidgetTester tester,
  ) async {
    Exercise? saved;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExerciseEditor(
            unitId: 'unit-1',
            groupId: 'group-1',
            onSave: (exercise) => saved = exercise,
            onDelete: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tipo de ejercicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completar huecos').last);
    await tester.pumpAndSettle();

    await _enterText(tester, 'Instrucciones', 'Completa');
    await _enterText(
      tester,
      'Frase suelta o texto breve',
      'Un libro (___) interesante.',
    );
    await tester.ensureVisible(find.text('Aceptar que el hueco 1 quede vacío'));
    await tester.pump();
    await tester.tap(find.text('Aceptar que el hueco 1 quede vacío'));
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(saved, isNotNull);
    expect(saved!.data['answerGroups'], [
      {
        'answers': [''],
      },
    ]);
  });

  testWidgets('Fill blanks editor accepts two underscores', (
    WidgetTester tester,
  ) async {
    Exercise? saved;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExerciseEditor(
            unitId: 'unit-1',
            groupId: 'group-1',
            onSave: (exercise) => saved = exercise,
            onDelete: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tipo de ejercicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completar huecos').last);
    await tester.pumpAndSettle();

    await _enterText(tester, 'Instrucciones', 'Completa');
    await _enterText(
      tester,
      'Frase suelta o texto breve',
      'Madrid __ la capital.',
    );
    await _enterText(tester, 'Respuesta correcta del hueco 1', 'es');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(saved, isNotNull);
  });

  testWidgets('Fill blanks editor counts mixed markers', (
    WidgetTester tester,
  ) async {
    Exercise? saved;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExerciseEditor(
            unitId: 'unit-1',
            groupId: 'group-1',
            onSave: (exercise) => saved = exercise,
            onDelete: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tipo de ejercicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completar huecos').last);
    await tester.pumpAndSettle();

    await _enterText(tester, 'Instrucciones', 'Completa');
    await _enterText(
      tester,
      'Frase suelta o texto breve',
      'Hoy (___) al parque y __ a casa.',
    );
    await _enterText(tester, 'Respuesta correcta del hueco 1', 'fui');
    await _enterText(tester, 'Respuesta correcta del hueco 2', 'regresé');
    await tester.ensureVisible(find.text('Guardar'));
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(saved, isNotNull);
    expect(saved!.data['answerGroups'], [
      {
        'answers': ['fui'],
      },
      {
        'answers': ['regresé'],
      },
    ]);
  });

  testWidgets('Fill blanks editor inserts the standard marker', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExerciseEditor(
            unitId: 'unit-1',
            groupId: 'group-1',
            onSave: (_) {},
            onDelete: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tipo de ejercicio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completar huecos').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Insertar hueco numerado'));
    await tester.pump();
    await tester.tap(find.text('Insertar hueco numerado'));
    await tester.pump();

    final source = _textField(tester, 'Frase suelta o texto breve');
    expect(tester.widget<TextField>(source).controller!.text, '&ñ1&');
  });
}

Future<void> _enterText(WidgetTester tester, String label, String text) async {
  final field = _textField(tester, label);
  await tester.ensureVisible(field);
  await tester.pump();
  await tester.enterText(field, text);
  await tester.pump();
}

Finder _textField(WidgetTester tester, String label) {
  return find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );
}
