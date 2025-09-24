enum Tense { presente, indefinido, imperfecto, futuro, subjuntivoPresente }

String tenseLabel(Tense t) => switch (t) {
  Tense.presente => 'Presente',
  Tense.indefinido => 'Pretérito perfecto simple', // <- aquí
  Tense.imperfecto => 'Imperfecto',
  Tense.futuro => 'Futuro',
  Tense.subjuntivoPresente => 'Subjuntivo (presente)',
};

