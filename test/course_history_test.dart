import 'package:flutter_test/flutter_test.dart';
import 'package:verbos_app/core/auth/models/course_history.dart';

void main() {
  test('course history tracks started and completed units', () {
    final now = DateTime(2026, 1, 1);
    var history = const CourseHistory.empty();

    history = history.markUnitStarted(
      courseId: 'course-1',
      unitId: 'unit-1',
      now: now,
    );
    history = history.markUnitCompleted(
      courseId: 'course-1',
      unitId: 'unit-1',
      now: now.add(const Duration(minutes: 5)),
    );

    final entry = history.entryFor('course-1')!;
    expect(entry.startedUnitIds, {'unit-1'});
    expect(entry.completedUnitIds, {'unit-1'});
    expect(entry.isCourseCompleted(['unit-1']), isTrue);
    expect(entry.isCourseCompleted(['unit-1', 'unit-2']), isFalse);
  });
}
