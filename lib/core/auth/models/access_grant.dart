class AccessGrant {
  const AccessGrant({
    required this.ownedCourseIds,
    required this.ownedSectionIds,
    required this.subscriptionExpiresAt,
  });

  const AccessGrant.empty()
      : ownedCourseIds = const {},
        ownedSectionIds = const {},
        subscriptionExpiresAt = null;

  final Set<String> ownedCourseIds;
  final Set<String> ownedSectionIds;
  final DateTime? subscriptionExpiresAt;

  bool hasActiveSubscription(DateTime now) {
    final expiresAt = subscriptionExpiresAt;
    return expiresAt != null && expiresAt.isAfter(now);
  }

  bool canAccessCourse(String courseId, DateTime now) {
    return ownedCourseIds.contains(courseId) ||
        hasActiveSubscription(now);
  }

  bool canAccessSection(
    String courseId,
    String sectionId,
    bool isFreemium,
    DateTime now,
  ) {
    return isFreemium ||
        ownedSectionIds.contains(sectionId) ||
        canAccessCourse(courseId, now);
  }

  factory AccessGrant.fromFirestore(Map<String, dynamic> data) {
    return AccessGrant(
      ownedCourseIds:
          (data['ownedCourseIds'] as List<dynamic>? ?? [])
              .map((value) => value.toString())
              .toSet(),
      ownedSectionIds:
          (data['ownedSectionIds'] as List<dynamic>? ?? [])
              .map((value) => value.toString())
              .toSet(),
      subscriptionExpiresAt: _parseDate(data['subscriptionExpiresAt']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value != null && value.toString().contains('Timestamp')) {
      try {
        return (value as dynamic).toDate() as DateTime;
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
