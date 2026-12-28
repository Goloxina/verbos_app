import 'package:flutter/material.dart';

import '../models/lesson_language.dart';

class LessonLanguageProvider extends InheritedWidget {
  final String lessonId;
  final LanguageCode displayLanguage;
  final ValueChanged<LanguageCode> onLanguageChanged;

  const LessonLanguageProvider({
    super.key,
    required this.lessonId,
    required this.displayLanguage,
    required this.onLanguageChanged,
    required super.child,
  });

  String get displayLanguageCode => displayLanguage.code;

  static LessonLanguageProvider? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<LessonLanguageProvider>();
  }

  @override
  bool updateShouldNotify(LessonLanguageProvider oldWidget) {
    return lessonId != oldWidget.lessonId ||
        displayLanguage != oldWidget.displayLanguage ||
        onLanguageChanged != oldWidget.onLanguageChanged;
  }
}
