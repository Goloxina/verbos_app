import '../models/tense.dart';

String _key(String inf, Tense t, int p) => '$inf|${t.name}|$p';

const Map<String, String> conjMap = {
  // Presente
  'hablar|presente|1': 'hablo',
  'hablar|presente|2': 'hablas',
  'hablar|presente|3': 'habla',
  'hablar|presente|4': 'hablamos',
  'hablar|presente|5': 'habláis',
  'hablar|presente|6': 'hablan',

  'comer|presente|1': 'como',
  'comer|presente|2': 'comes',
  'comer|presente|3': 'come',
  'comer|presente|4': 'comemos',
  'comer|presente|5': 'coméis',
  'comer|presente|6': 'comen',

  'vivir|presente|1': 'vivo',
  'vivir|presente|2': 'vives',
  'vivir|presente|3': 'vive',
  'vivir|presente|4': 'vivimos',
  'vivir|presente|5': 'vivís',
  'vivir|presente|6': 'viven',

  'ser|presente|1': 'soy',
  'ser|presente|2': 'eres',
  'ser|presente|3': 'es',
  'ser|presente|4': 'somos',
  'ser|presente|5': 'sois',
  'ser|presente|6': 'son',

  'ir|presente|1': 'voy',
  'ir|presente|2': 'vas',
  'ir|presente|3': 'va',
  'ir|presente|4': 'vamos',
  'ir|presente|5': 'vais',
  'ir|presente|6': 'van',

  'tener|presente|1': 'tengo',
  'tener|presente|2': 'tienes',
  'tener|presente|3': 'tiene',
  'tener|presente|4': 'tenemos',
  'tener|presente|5': 'tenéis',
  'tener|presente|6': 'tienen',

  // Pretérito perfecto simple (indefinido)
  'hablar|indefinido|1': 'hablé',
  'comer|indefinido|1': 'comí',
  'vivir|indefinido|1': 'viví',
  'ser|indefinido|1': 'fui',
  'ir|indefinido|1': 'fui',
  'tener|indefinido|1': 'tuve',
};

String? getConj(String inf, Tense t, int p) => conjMap[_key(inf, t, p)];
