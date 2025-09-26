// Respuestas múltiples válidas según la dirección.
// EN → ES: el prompt viene en inglés y las opciones son en español.
const Map<String, List<String>> kMultiEnToEs = {
  'to be': ['ser', 'estar'],
  'to know': ['saber', 'conocer'],
  // añade aquí más cuando lo necesites
};

// ES → EN: el prompt viene en español y las opciones son en inglés.
const Map<String, List<String>> kMultiEsToEn = {
  'ser': ['to be'],
  'estar': ['to be'],
};
