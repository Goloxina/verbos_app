import '../models/verb.dart';

const demoVerbs = <Verb>[
  Verb(infinitive: 'hablar'),
  Verb(infinitive: 'comer'),
  Verb(infinitive: 'vivir'),
  Verb(infinitive: 'ser', irregular: true),
  Verb(infinitive: 'ir', irregular: true),
  Verb(infinitive: 'tener', irregular: true),
];

// Traducciones de demo para tarjetas ES→EN
const Map<String, String> enTranslations = {
  'hablar': 'to speak',
  'comer' : 'to eat',
  'vivir' : 'to live',
  'ser'   : 'to be',
  'ir'    : 'to go',
  'tener' : 'to have',
  'dormir': 'to sleep',
  'cocinar': 'to cook',
  'correr': 'to run',
  'dar': 'to give',
};
