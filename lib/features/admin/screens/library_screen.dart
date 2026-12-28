import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/admin_state.dart';
import '../models/vocabulary_entry.dart';
import '../models/vocabulary_category.dart';
import '../services/vocabulary_service.dart';
import '../widgets/search_bar.dart';
import '../widgets/filter_chips.dart';
import 'entry_editor_screen.dart';

/// Pantalla de la biblioteca de vocabulario.
///
/// Muestra lista de entradas con búsqueda, filtros combinables,
/// ordenación y acceso a edición.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _searchQuery = '';
  PartOfSpeech? _filterPos;
  Gender? _filterGender;
  CefrLevel? _filterLevel;
  String? _filterCategory;
  bool? _filterApproved;
  SortBy _sortBy = SortBy.word;
  SortOrder _sortOrder = SortOrder.ascending;
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminState>();
    final service = admin.service;
    final categories = service.categories;

    // Obtener datos filtrados y ordenados
    var results = service.searchAndFilter(
      query: _searchQuery,
      partOfSpeech: _filterPos,
      gender: _filterGender,
      level: _filterLevel,
      categoryId: _filterCategory,
      isApproved: _filterApproved,
    );
    results = service.sortBy(sortBy: _sortBy, sortOrder: _sortOrder);

    return Column(
      children: [
        // --- BARRA DE BÚSQUEDA + FILTROS ---
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SearchBarWidget(
                hintText: 'Buscar por palabra, traducción, significado...',
                initialValue: _searchQuery,
                onChanged: (q) => setState(() => _searchQuery = q),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => setState(() => _showFilters = !_showFilters),
                      icon: Icon(
                        Icons.filter_list,
                        color: _showFilters
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      label: Text(_showFilters ? 'Ocultar filtros' : 'Filtrar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<SortBy>(
                      initialValue: _sortBy,
                      decoration: const InputDecoration(
                        labelText: 'Ordenar por',
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: SortBy.values.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(_sortLabel(s)),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => _sortBy = v!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: _sortOrder == SortOrder.ascending ? 'Ascendente' : 'Descendente',
                    icon: Icon(
                      _sortOrder == SortOrder.ascending ? Icons.arrow_upward : Icons.arrow_downward,
                      color: _sortOrder == SortOrder.descending
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    onPressed: () => setState(
                      () => _sortOrder =
                          _sortOrder == SortOrder.ascending ? SortOrder.descending : SortOrder.ascending,
                    ),
                  ),
                ],
              ),
              if (_showFilters) ...[
                const SizedBox(height: 8),
                _buildFilterSection('Tipo gramatical', PartOfSpeech.values.map((p) {
                  return FilterChipData(value: p.name, label: p.label);
                }).toList(), _filterPos?.name, (v) {
                  setState(() {
                    _filterPos = v == null ? null : PartOfSpeech.values.firstWhere((p) => p.name == v);
                  });
                }),
                const SizedBox(height: 4),
                _buildFilterSection('Nivel CEFR', CefrLevel.values.map((l) {
                  return FilterChipData(value: l.name, label: l.label);
                }).toList(), _filterLevel?.name, (v) {
                  setState(() {
                    _filterLevel = v == null ? null : CefrLevel.values.firstWhere((l) => l.name == v);
                  });
                }),
                const SizedBox(height: 4),
                _buildFilterSection('Aprobada', [
                  const FilterChipData(value: 'true', label: 'Sí'),
                  const FilterChipData(value: 'false', label: 'No'),
                ], _filterApproved?.toString(), (v) {
                  setState(() {
                    if (v == 'true') {
                      _filterApproved = true;
                    } else if (v == 'false') _filterApproved = false;
                    else _filterApproved = null;
                  });
                }),
              ],
            ],
          ),
        ),

        // --- CONTADOR DE RESULTADOS ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '${results.length} de ${service.entryCount} entradas',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),

        const SizedBox(height: 8),

        // --- LISTA DE ENTRADAS ---
        Expanded(
          child: results.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isEmpty
                            ? 'No hay entradas en la biblioteca'
                            : 'No se encontraron resultados',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      if (_searchQuery.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Pulsa + para añadir una entrada',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: results.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = results[index];
                    final category = categories.firstWhere(
                      (c) => c.id == entry.categoryId,
                      orElse: () => VocabularyCategory(id: '', name: '—', description: ''),
                    );

                    return ListTile(
                      leading: _CefrBadge(level: entry.level, isApproved: entry.isApproved),
                      title: Text(
                        entry.word,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (entry.translations.isNotEmpty)
                            Text(
                              entry.translations.map((t) => t.text).join(', '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                entry.partOfSpeech.label,
                                style: const TextStyle(fontSize: 11),
                              ),
                              if (category.name.isNotEmpty) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '• ${category.name}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!entry.isApproved)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Pendiente',
                                style: TextStyle(fontSize: 10, color: Colors.orange),
                              ),
                            ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EntryEditorScreen(entry: entry),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () => _confirmDelete(context, entry),
                          ),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EntryEditorScreen(entry: entry),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(
    String title,
    Iterable<FilterChipData> chips,
    String? selectedValue,
    ValueChanged<String?> onSelected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        FilterChipsWidget(
          chips: chips.toList(),
          selectedValues: selectedValue != null ? {selectedValue} : {},
          onSelected: (v) => onSelected(v == selectedValue ? null : v),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, VocabularyEntry entry) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar entrada'),
        content: Text('¿Eliminar "${entry.word}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              context.read<AdminState>().deleteEntry(entry.id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  String _sortLabel(SortBy sortBy) {
    switch (sortBy) {
      case SortBy.word:
        return 'Palabra';
      case SortBy.level:
        return 'Nivel';
      case SortBy.createdAt:
        return 'Creación';
      case SortBy.updatedAt:
        return 'Actualización';
      case SortBy.partOfSpeech:
        return 'Tipo';
      case SortBy.approval:
        return 'Aprobación';
    }
  }
}

class _CefrBadge extends StatelessWidget {
  final CefrLevel level;
  final bool isApproved;
  const _CefrBadge({required this.level, required this.isApproved});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _cefrColor(level);

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: isApproved ? color : theme.colorScheme.outlineVariant,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          level.label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  Color _cefrColor(CefrLevel level) {
    switch (level) {
      case CefrLevel.a1:
        return const Color(0xFF81C784);
      case CefrLevel.a2:
        return const Color(0xFF4CAF50);
      case CefrLevel.b1:
        return const Color(0xFFFFEE58);
      case CefrLevel.b2:
        return const Color(0xFFFFA726);
      case CefrLevel.c1:
        return const Color(0xFFE57373);
      case CefrLevel.c2:
        return const Color(0xFFEF5350);
    }
  }
}
