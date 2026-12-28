import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/course_history.dart';
import 'course_history_repository.dart';

class FirestoreCourseHistoryRepository implements CourseHistoryRepository {
  FirestoreCourseHistoryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<CourseHistory?> loadHistory(String uid) async {
    final snapshot = await _firestore
        .collection('courseHistory')
        .doc(uid)
        .get();
    if (!snapshot.exists || snapshot.data() == null) return null;
    return CourseHistory.fromFirestore(snapshot.data()!);
  }

  @override
  Future<void> saveHistory(String uid, CourseHistory history) async {
    await _firestore
        .collection('courseHistory')
        .doc(uid)
        .set(history.toFirestore());
  }
}
