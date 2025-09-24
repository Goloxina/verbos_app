// lib/core/models/verb.dart
class Verb {
  final String infinitive;
  final bool irregular;
  /// Traducción (para tarjetas). Opcional.
  final String? translation;

  const Verb({
    required this.infinitive,
    this.irregular = false,
    this.translation,
  });
}
