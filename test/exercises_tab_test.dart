import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbos_app/features/courses/admin/widgets/exercises_tab.dart';
import 'package:verbos_app/features/courses/models/exercise_group.dart';

void main() {
  testWidgets('ExercisesTab opens exercise creation from a group', (
    WidgetTester tester,
  ) async {
    String? addedToGroup;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExercisesTab(
            groups: [ExerciseGroup(id: 'group-1', title: 'Grupo')],
            exercises: const [],
            onAddGroup: () {},
            onAddExercise: (groupId) => addedToGroup = groupId,
            onEditExercise: (_, __) {},
            onRemoveExercise: (_, __) {},
            onRemoveGroup: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Grupo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Añadir ejercicio'));
    await tester.pump();

    expect(addedToGroup, 'group-1');
  });
}
