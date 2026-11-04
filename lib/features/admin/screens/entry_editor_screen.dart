import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/admin_state.dart';
import '../models/vocabulary_entry.dart';
import '../services/vocabulary_validation.dart';
import '../widgets/entry_form_fields.dart';

/// Pantalla de edición/creación de entrada de vocabulario.
///
/// Muestra el formulario con secciones desplegables y botones
/// de guardar/cancelar.
class EntryEditorScreen extends StatefulWidget {
  final VocabularyEntry? entry;

  const EntryEditorScreen({super.key, this.entry});

  @override
  State<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

class _EntryEditorScreenState extends State<EntryEditorScreen> {
  VocabularyEntry? _currentEntry;
  bool _isDirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _currentEntry = widget.entry;
  }

  void _onEntryChanged(VocabularyEntry entry) {
    setState(() {
      _currentEntry = entry;
      _isDirty = true;
    });
  }

  Future<void> _save() async {
    if (_currentEntry == null) return;

    // Validar
    final errors = VocabularyValidation.validate(_currentEntry!);
    if (errors.isNotEmpty) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Errores de validación'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: errors.map((e) => Text('• $e')).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (widget.entry == null) {
        // Crear nueva — usar el entry directamente (id ya generado en _notifyChange)
        final entry = _currentEntry!.copyWith(
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await context.read<AdminState>().createEntry(entry);
      } else {
        // Actualizar existente
        final entry = _currentEntry!.copyWith(
          updatedAt: DateTime.now(),
        );
        await context.read<AdminState>().updateEntry(entry);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.entry == null
                ? 'Entrada creada correctamente'
                : 'Entrada actualizada correctamente',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminState>();
    final categories = admin.service.categories;
    final isEditing = widget.entry != null;

    return PopScope(
      canPop: !_isDirty,
      onPopInvoked: (didPop) async {
        if (didPop || !_isDirty) return;
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('¿Salir sin guardar?'),
            content: const Text('Hay cambios sin guardar. ¿Deseas salir?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Seguir editando'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Salir'),
              ),
            ],
          ),
        );
        if (shouldPop == true) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Editar entrada' : 'Nueva entrada'),
          actions: [
            if (_isSaving)
              const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('Guardar'),
              ),
          ],
        ),
        body: _currentEntry == null
            ? const Center(child: Text('Entrada no encontrada'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: EntryFormFields(
                  entry: _currentEntry,
                  categories: categories,
                  onChanged: _onEntryChanged,
                ),
              ),
      ),
    );
  }
}
