import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/admin_state.dart';
import 'screens/library_screen.dart';
import 'screens/category_manager_screen.dart';
import 'screens/list_manager_screen.dart';
import 'screens/entry_editor_screen.dart';

/// Pantalla principal del módulo de administración.
///
/// Navegación con BottomNavigationBar entre:
/// 0 — Biblioteca
/// 1 — Categorías
/// 2 — Listas
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(admin.titles[admin.currentIndex]),
        actions: [
          // Botón de estadísticas rápidas
          IconButton(
            tooltip: 'Estadísticas',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => _showStats(context),
          ),
        ],
      ),
      body: IndexedStack(
        index: admin.currentIndex,
        children: const [
          LibraryScreen(),
          CategoryManagerScreen(),
          ListManagerScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: admin.currentIndex,
        onTap: admin.navigateTo,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.library_books),
            label: 'Biblioteca',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Categorías',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Listas',
          ),
        ],
      ),
      floatingActionButton: admin.currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EntryEditorScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
              tooltip: 'Nueva entrada',
            )
          : admin.currentIndex == 1
              ? FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CategoryEditorScreen(),
                      ),
                    );
                  },
                  child: const Icon(Icons.add),
                  tooltip: 'Nueva categoría',
                )
              : FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ListEditorScreen(),
                      ),
                    );
                  },
                  child: const Icon(Icons.add),
                  tooltip: 'Nueva lista',
                ),
    );
  }

  void _showStats(BuildContext context) {
    final admin = context.read<AdminState>();
    final stats = admin.stats;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Estadísticas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StatRow(label: 'Total entradas', value: stats['total']?.toString() ?? '0'),
            _StatRow(label: 'Aprobadas', value: stats['approved']?.toString() ?? '0'),
            _StatRow(label: 'Pendientes', value: stats['pending']?.toString() ?? '0'),
            _StatRow(label: 'Categorías', value: stats['categories']?.toString() ?? '0'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
