import '../models/course_history.dart';

abstract class CourseHistoryRepository {
  Future<CourseHistory?> loadHistory(String uid);

  Future<void> saveHistory(String uid, CourseHistory history);
}
