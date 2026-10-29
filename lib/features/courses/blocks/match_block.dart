// lib/features/courses/blocks/match_block.dart
//
// Ejercicio de emparejar columnas.
// El usuario selecciona un elemento de la columna izquierda y luego
// su pareja en la columna derecha.
// Muestra el progreso y verifica al completar todos los pares.

import 'package:flutter/material.dart';
import 'dart:math';
import '../models/block.dart';

class MatchBlockWidget extends StatefulWidget {
  final MatchBlock block;

  const MatchBlockWidget(this.block, {super.key});

  @override
  State<MatchBlockWidget> createState() => _MatchBlockWidgetState();
}

class _MatchBlockWidgetState extends State<MatchBlockWidget> {
  String? _selectedLeft; // Elemento izquierdo seleccionado
  final Map<String, String?> _matches = {}; // left -> right seleccionado
  bool _hasCompleted = false;

  // Copia desordenada de la columna derecha
  late final List<String> _rightItems;

  @override
  void initState() {
    super.initState();
    // Desordenar la columna derecha
    _rightItems = widget.block.pairs.map((p) => p.right).toList()..shuffle(Random());
  }

  void _onLeftTap(String left) {
    if (_hasCompleted) return;
    setState(() {
      _selectedLeft = _selectedLeft == left ? null : left;
    });
  }

  void _onRightTap(String right) {
    if (_selectedLeft == null || _hasCompleted) return;

    setState(() {
      _matches[_selectedLeft!] = right;
      _selectedLeft = null;
    });

    // Verificar si todos están emparejados correctamente
    _checkCompletion();
  }

  void _checkCompletion() {
    if (_matches.length < widget.block.pairs.length) return;

    bool allCorrect = true;
    for (final pair in widget.block.pairs) {
      if (_matches[pair.left] != pair.right) {
        allCorrect = false;
        break;
      }
    }

    if (allCorrect) {
      setState(() {
        _hasCompleted = true;
      });
    }
  }

  void _reset() {
    setState(() {
      _selectedLeft = null;
      _matches.clear();
      _hasCompleted = false;
      _rightItems.clear();
      _rightItems.addAll(widget.block.pairs.map((p) => p.right).toList()..shuffle(Random()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final block = widget.block;
    final progress = _matches.length;
    final total = block.pairs.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título y progreso
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.link,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      block.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                Text(
                  '$progress/$total',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            // Barra de progreso
            LinearProgressIndicator(
              value: progress / total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            // Columnas de emparejar
            if (!_hasCompleted)
              Row(
                children: [
                  // Columna izquierda (fija, orden original)
                  Expanded(
                    child: Column(
                      children: block.pairs.map((pair) {
                        final isSelected = _selectedLeft == pair.left;
                        final isMatched = _matches.containsKey(pair.left);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () => _onLeftTap(pair.left),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary.withOpacity(0.2)
                                    : isMatched
                                        ? Colors.green.withOpacity(0.1)
                                        : theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : isMatched
                                          ? Colors.green
                                          : theme.colorScheme.outlineVariant,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                pair.left,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isMatched
                                      ? Colors.green
                                      : null,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Columna derecha (desordenada)
                  Expanded(
                    child: Column(
                      children: _rightItems.map((right) {
                        // Encontrar el par correspondiente
                        final pair = block.pairs.firstWhere(
                          (p) => p.right == right,
                          orElse: () => MatchPair(left: '', right: right),
                        );
                        final isMatched = _matches.values.contains(right);
                        final canTap = _selectedLeft != null && !isMatched;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: canTap ? () => _onRightTap(right) : null,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: isMatched
                                    ? Colors.green.withOpacity(0.1)
                                    : theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                                border: Border.all(
                                  color: isMatched
                                      ? Colors.green
                                      : theme.colorScheme.outlineVariant,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                right,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isMatched ? Colors.green : null,
                                  fontSize: canTap ? null : 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            // Mensaje de éxito
            if (_hasCompleted)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.celebration, size: 48, color: Colors.green),
                    const SizedBox(height: 8),
                    Text(
                      '¡Perfecto! Has emparejado todo correctamente.',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Jugar de nuevo'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
