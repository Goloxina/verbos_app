import 'package:flutter/material.dart';
import '../models/vocabulary_entry.dart';
import '../models/vocabulary_category.dart';

/// Campos dinámicos del formulario de entrada.
///
/// Muestra secciones desplegables para:
/// - Palabra
/// - Traducciones (dinámicas, múltiples)
/// - Significados (dinámicos, múltiples)
/// - Ejemplos (dinámicos, múltiples)
/// - Tipo gramatical, género, nivel, categoría, etc.
class EntryFormFields extends StatefulWidget {
  final VocabularyEntry? entry; // null = nueva entrada
  final List<VocabularyCategory> categories;
  final ValueChanged<VocabularyEntry> onChanged;

  const EntryFormFields({
    super.key,
    this.entry,
    required this.categories,
    required this.onChanged,
  });

  @override
  State<EntryFormFields> createState() => _EntryFormFieldsState();
}

class _EntryFormFieldsState extends State<EntryFormFields> {
  late TextEditingController _wordController;
  late TextEditingController _notesController;

  // Traducciones
  final List<MapEntry<GlobalKey<FormFieldState<String>>, TextEditingController>> _translations = [];

  // Significados
  final List<MapEntry<GlobalKey<FormFieldState<String>>, TextEditingController>> _meanings = [];

  // Ejemplos
  final List<MapEntry<GlobalKey<FormFieldState<String>>, TextEditingController>> _examples = [];

  // Selectores
  PartOfSpeech _partOfSpeech = PartOfSpeech.noun;
  Gender? _gender = Gender.noGender;
  WordRegister? _register = WordRegister.neutral;
  CefrLevel _level = CefrLevel.a1;
  String _categoryId = '';

  @override
  void initState() {
    super.initState();
    _wordController = TextEditingController(text: widget.entry?.word ?? '');
    _notesController = TextEditingController(text: widget.entry?.notes ?? '');

    // Inicializar traducciones
    final initialTranslations = widget.entry?.translations ?? [Translation(languageCode: 'en', text: '', isPrimary: true)];
    for (final t in initialTranslations) {
      _addTranslation(t);
    }

    // Inicializar significados
    final initialMeanings = widget.entry?.meanings ?? [Meaning(order: 0, definition: '')];
    for (int i = 0; i < initialMeanings.length; i++) {
      _addMeaning(initialMeanings[i]);
    }

    // Inicializar ejemplos
    final initialExamples = widget.entry?.examples ?? [Example(sentence: '')];
    for (final e in initialExamples) {
      _addExample(e);
    }

    // Inicializar selectores
    _partOfSpeech = widget.entry?.partOfSpeech ?? PartOfSpeech.noun;
    _gender = widget.entry?.gender ?? Gender.noGender;
    _register = widget.entry?.register ?? WordRegister.neutral;
    _level = widget.entry?.level ?? CefrLevel.a1;
    _categoryId = widget.entry?.categoryId ?? '';
  }

  @override
  void dispose() {
    _wordController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addTranslation([Translation? t]) {
    final key = GlobalKey<FormFieldState<String>>();
    final controller = TextEditingController(text: t?.text ?? '');
    setState(() {
      _translations.add(MapEntry(key, controller));
    });
    _notifyChange();
  }

  void _removeTranslation(int index) {
    if (_translations.length <= 1) return; // siempre al menos una
    final entry = _translations.removeAt(index);
    entry.value.dispose();
    setState(() {});
    _notifyChange();
  }

  void _addMeaning([Meaning? m]) {
    final key = GlobalKey<FormFieldState<String>>();
    final controller = TextEditingController(text: m?.definition ?? '');
    setState(() {
      _meanings.add(MapEntry(key, controller));
    });
    _notifyChange();
  }

  void _removeMeaning(int index) {
    if (_meanings.length <= 1) return;
    final entry = _meanings.removeAt(index);
    entry.value.dispose();
    setState(() {});
    _notifyChange();
  }

  void _addExample([Example? e]) {
    final key = GlobalKey<FormFieldState<String>>();
    final controller = TextEditingController(text: e?.sentence ?? '');
    setState(() {
      _examples.add(MapEntry(key, controller));
    });
    _notifyChange();
  }

  void _removeExample(int index) {
    if (_examples.length <= 1) return;
    final entry = _examples.removeAt(index);
    entry.value.dispose();
    setState(() {});
    _notifyChange();
  }

  void _notifyChange() {
    final translations = _translations
        .map((e) => Translation(
              languageCode: _translations.indexOf(e) == 0 ? 'en' : 'fr',
              text: e.value.text,
              isPrimary: _translations.indexOf(e) == 0,
            ))
        .toList();

    final meanings = _meanings
        .map((e) => Meaning(
              order: _meanings.indexOf(e),
              definition: e.value.text,
            ))
        .toList();

    final examples = _examples
        .map((e) => Example(sentence: e.value.text))
        .toList();

    final entry = VocabularyEntry(
      id: widget.entry?.id ?? 'entry-${DateTime.now().millisecondsSinceEpoch}',
      word: _wordController.text,
      translations: translations,
      meanings: meanings,
      examples: examples,
      partOfSpeech: _partOfSpeech,
      gender: _gender,
      register: _register,
      level: _level,
      categoryId: _categoryId,
      notes: _notesController.text,
      createdAt: widget.entry?.createdAt,
      updatedAt: DateTime.now(),
      isApproved: widget.entry?.isApproved ?? false,
    );

    widget.onChanged(entry);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- PALABRA ---
        TextField(
          controller: _wordController,
          onChanged: (_) => _notifyChange(),
          decoration: InputDecoration(
            labelText: 'Palabra',
            hintText: 'ej: correr',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          ),
        ),
        const SizedBox(height: 16),

        // --- TIPO GRAMATICAL ---
        DropdownButtonFormField<PartOfSpeech>(
          initialValue: _partOfSpeech,
          decoration: InputDecoration(
            labelText: 'Tipo gramatical',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: PartOfSpeech.values.map((pos) {
            return DropdownMenuItem(
              value: pos,
              child: Text(pos.label),
            );
          }).toList(),
          onChanged: (v) {
            setState(() => _partOfSpeech = v!);
            _notifyChange();
          },
        ),
        const SizedBox(height: 16),

        // --- GÉNERO ---
        DropdownButtonFormField<Gender?>(
          initialValue: _gender,
          decoration: InputDecoration(
            labelText: 'Género',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('—')),
            ...Gender.values.map((g) {
              return DropdownMenuItem(
                value: g,
                child: Text(g.label),
              );
            }),
          ],
          onChanged: (v) {
            setState(() => _gender = v);
            _notifyChange();
          },
        ),
        const SizedBox(height: 16),

        // --- NIVEL CEFR ---
        DropdownButtonFormField<CefrLevel>(
          initialValue: _level,
          decoration: InputDecoration(
            labelText: 'Nivel CEFR',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: CefrLevel.values.map((l) {
            return DropdownMenuItem(
              value: l,
              child: Text(l.label),
            );
          }).toList(),
          onChanged: (v) {
            setState(() => _level = v!);
            _notifyChange();
          },
        ),
        const SizedBox(height: 16),

        // --- CATEGORÍA ---
        DropdownButtonFormField<String>(
          initialValue: widget.categories.isNotEmpty && _categoryId.isEmpty
              ? widget.categories.first.id
              : (_categoryId.isNotEmpty ? _categoryId : null),
          decoration: InputDecoration(
            labelText: 'Categoría',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: [
            const DropdownMenuItem<String>(value: null, child: Text('— Sin categoría —')),
            ...widget.categories.map((c) {
              return DropdownMenuItem<String>(
                value: c.id,
                child: Text(c.name),
              );
            }),
          ],
          onChanged: (v) {
            setState(() => _categoryId = v ?? '');
            _notifyChange();
          },
        ),
        const SizedBox(height: 16),

        // --- TRADUCCIONES ---
        _SectionHeader(title: 'Traducciones', icon: Icons.translate),
        ..._buildTranslationFields(),
        TextButton.icon(
          onPressed: () => _addTranslation(),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Añadir traducción'),
        ),
        const SizedBox(height: 16),

        // --- SIGNIFICADOS ---
        _SectionHeader(title: 'Significados', icon: Icons.format_list_bulleted),
        ..._buildMeaningFields(),
        TextButton.icon(
          onPressed: () => _addMeaning(),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Añadir significado'),
        ),
        const SizedBox(height: 16),

        // --- EJEMPLOS ---
        _SectionHeader(title: 'Ejemplos', icon: Icons.format_quote),
        ..._buildExampleFields(),
        TextButton.icon(
          onPressed: () => _addExample(),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Añadir ejemplo'),
        ),
        const SizedBox(height: 16),

        // --- NOTAS ---
        TextField(
          controller: _notesController,
          onChanged: (_) => _notifyChange(),
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Notas del profesor',
            hintText: 'Notas internas, observaciones...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTranslationFields() {
    return _translations.asMap().entries.map((entry) {
      final i = entry.key;
      final e = entry.value;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: e.value,
                onChanged: (_) => _notifyChange(),
                decoration: InputDecoration(
                  labelText: i == 0 ? 'Inglés (principal)' : 'Otro idioma',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
                  suffixIcon: i > 0
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => _removeTranslation(i),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildMeaningFields() {
    return _meanings.asMap().entries.map((entry) {
      final i = entry.key;
      final e = entry.value;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: e.value,
                onChanged: (_) => _notifyChange(),
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Definición del significado',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
                  suffixIcon: i > 0
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => _removeMeaning(i),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildExampleFields() {
    return _examples.asMap().entries.map((entry) {
      final i = entry.key;
      final e = entry.value;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${i + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: e.value,
                onChanged: (_) => _notifyChange(),
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Ejemplo de uso',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
                  suffixIcon: i > 0
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => _removeExample(i),
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
