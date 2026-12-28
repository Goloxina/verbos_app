class CourseHistoryEntry {
  const CourseHistoryEntry({
    required this.courseId,
    required this.startedUnitIds,
    required this.completedUnitIds,
    required this.startedAt,
    required this.updatedAt,
  });

  final String courseId;
  final Set<String> startedUnitIds;
  final Set<String> completedUnitIds;
  final DateTime startedAt;
  final DateTime updatedAt;

  bool isUnitCompleted(String unitId) => completedUnitIds.contains(unitId);

  bool isCourseCompleted(List<String> courseUnitIds) {
    if (courseUnitIds.isEmpty) return false;
    return courseUnitIds.every(completedUnitIds.contains);
  }

  CourseHistoryEntry copyWith({
    Set<String>? startedUnitIds,
    Set<String>? completedUnitIds,
    DateTime? updatedAt,
  }) {
    return CourseHistoryEntry(
      courseId: courseId,
      startedUnitIds: startedUnitIds ?? this.startedUnitIds,
      completedUnitIds: completedUnitIds ?? this.completedUnitIds,
      startedAt: startedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'startedUnitIds': startedUnitIds.toList(),
      'completedUnitIds': completedUnitIds.toList(),
      'startedAt': startedAt,
      'updatedAt': updatedAt,
    };
  }

  factory CourseHistoryEntry.fromFirestore(
    String courseId,
    Map<String, dynamic> data,
  ) {
    return CourseHistoryEntry(
      courseId: courseId,
      startedUnitIds: _parseIds(data['startedUnitIds']),
      completedUnitIds: _parseIds(data['completedUnitIds']),
      startedAt: _parseDate(data['startedAt']) ?? DateTime.now(),
      updatedAt: _parseDate(data['updatedAt']) ?? DateTime.now(),
    );
  }

  static Set<String> _parseIds(Object? value) {
    if (value is! List) return {};
    return value.whereType<String>().toSet();
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value != null) {
      try {
        return (value as dynamic).toDate() as DateTime;
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}

class CourseHistory {
  const CourseHistory({required this.entries});

  const CourseHistory.empty() : entries = const {};

  final Map<String, CourseHistoryEntry> entries;

  CourseHistoryEntry? entryFor(String courseId) => entries[courseId];

  CourseHistory markUnitStarted({
    required String courseId,
    required String unitId,
    required DateTime now,
  }) {
    final current = entries[courseId];
    final entry = current == null
        ? CourseHistoryEntry(
            courseId: courseId,
            startedUnitIds: {unitId},
            completedUnitIds: const {},
            startedAt: now,
            updatedAt: now,
          )
        : current.copyWith(
            startedUnitIds: {...current.startedUnitIds, unitId},
            updatedAt: now,
          );
    return CourseHistory(entries: {...entries, courseId: entry});
  }

  CourseHistory markUnitCompleted({
    required String courseId,
    required String unitId,
    required DateTime now,
  }) {
    final current = entries[courseId];
    final entry = current == null
        ? CourseHistoryEntry(
            courseId: courseId,
            startedUnitIds: {unitId},
            completedUnitIds: {unitId},
            startedAt: now,
            updatedAt: now,
          )
        : current.copyWith(
            startedUnitIds: {...current.startedUnitIds, unitId},
            completedUnitIds: {...current.completedUnitIds, unitId},
            updatedAt: now,
          );
    return CourseHistory(entries: {...entries, courseId: entry});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'courses': {
        for (final entry in entries.values) entry.courseId: entry.toFirestore(),
      },
      'updatedAt': DateTime.now(),
    };
  }

  factory CourseHistory.fromFirestore(Map<String, dynamic> data) {
    final rawCourses = data['courses'];
    if (rawCourses is! Map) return const CourseHistory.empty();

    final entries = <String, CourseHistoryEntry>{};
    for (final rawEntry in rawCourses.entries) {
      if (rawEntry.key is! String || rawEntry.value is! Map) continue;
      final courseId = rawEntry.key as String;
      entries[courseId] = CourseHistoryEntry.fromFirestore(
        courseId,
        Map<String, dynamic>.from(rawEntry.value as Map),
      );
    }
    return CourseHistory(entries: entries);
  }
}
