class Verb {
  final String infinitive;
  final bool irregular;
  const Verb({required this.infinitive, this.irregular = false});
}

// Esquema futuro para polisemia/reflexivos:
class VerbEntry {
  final String lemma;
  final bool irregular;
  final List<Sense> senses;
  final List<String> tags; // p.ej. ['18+']
  const VerbEntry({
    required this.lemma,
    this.irregular = false,
    this.senses = const [],
    this.tags = const [],
  });
}

class Sense {
  final bool reflexive; // "meterse"
  final String glossES; // definición breve en español
  final Map<String, List<String>> translations; // {'en': ['to put in', ...]}
  final List<String> notes;
  final List<String> examplesES;
  final List<String> examplesEN;
  final int minAge; // 0, 16, 18 (ampliaremos si quieres)
  const Sense({
    required this.reflexive,
    required this.glossES,
    required this.translations,
    this.notes = const [],
    this.examplesES = const [],
    this.examplesEN = const [],
    this.minAge = 0,
  });
}
