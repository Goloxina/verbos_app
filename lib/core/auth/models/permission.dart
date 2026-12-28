enum Permission {
  coursesCreate('courses.create'),
  coursesManage('courses.manage'),
  coursesPublish('courses.publish'),
  usersManage('users.manage'),
  contentReadAll('content.readAll'),
  vocabularyManage('vocabulary.manage'),
  analyticsView('analytics.view');

  const Permission(this.firestoreValue);

  final String firestoreValue;

  static Permission? fromFirestore(Object? value) {
    if (value is! String) return null;
    return Permission.values
        .where((permission) => permission.firestoreValue == value)
        .firstOrNull;
  }
}
