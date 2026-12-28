enum LanguageCode {
  es('es', 'Español'),
  ru('ru', 'Русский'),
  en('en', 'English');

  const LanguageCode(this.code, this.label);

  final String code;
  final String label;
}
