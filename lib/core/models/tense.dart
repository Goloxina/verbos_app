enum Tense { presente, indefinido, imperfecto, futuro, subjuntivoPresente }

String tenseLabel(Tense t) => switch (t) {
  Tense.presente => 'Presente',
  // Mostramos tu preferencia:
  Tense.indefinido => 'Pretérito perfecto simple',
  Tense.imperfecto => 'Imperfecto',
  Tense.futuro => 'Futuro',
  Tense.subjuntivoPresente => 'Subjuntivo (presente)',
};
