// lib/features/courses/blocks/order_block.dart
//
// Ejercicio de ordenar palabras para formar una frase correcta.
// El usuario toca las palabras en el orden correcto.
// Muestra feedback visual al completar.

import 'package:flutter/material.dart';
import '../models/block.dart';

class OrderBlockWidget extends StatefulWidget {
  final OrderBlock block;

  const OrderBlockWidget(this.block, {super.key});

  @override
  State<OrderBlockWidget> createState() => _OrderBlockWidgetState();
}

class _OrderBlockWidgetState extends State<OrderBlockWidget> {
  List<String> _selectedWords = [];
  bool _hasAnswered = false;
  bool _isCorrect = false;

  // Palabras desordenadas (pool)
  List<String> get _poolWords {
    final correctWords = widget.block.correctOrder.split(' ');
    final shuffled = List<String>.from(correctWords)..shuffle();
    // Asegurar que no esté en el orden correcto
    if (shuffled.join(' ') == widget.block.correctOrder) {
      // Intercambiar dos palabras al azar
      final i1 = shuffled.length > 1 ? 0 : 0;
      final i2 = shuffled.length > 1 ? 1 : 0;
      final temp = shuffled[i1];
      shuffled[i1] = shuffled[i2];
      shuffled[i2] = temp;
    }
    return shuffled;
  }

  bool get _isComplete => _selectedWords.length == widget.block.correctOrder.split(' ').length;

  void _onWordTap(String word, int poolIndex) {
    if (_hasAnswered) return;

    setState(() {
      // Si ya está seleccionado, quitarlo
      if (_selectedWords.contains(word)) {
        _selectedWords.remove(word);
      } else {
        _selectedWords.add(word);
      }
    });

    // Verificar si está completo
    if (_selectedWords.length == widget.block.correctOrder.split(' ').length) {
      _checkAnswer();
    }
  }

  void _checkAnswer() {
    final userAnswer = _selectedWords.join(' ');
    final correct = userAnswer.toLowerCase() == widget.block.correctOrder.toLowerCase();

    setState(() {
      _isCorrect = correct;
      _hasAnswered = true;
    });
  }

  void _reset() {
    setState(() {
      _selectedWords.clear();
      _hasAnswered = false;
      _isCorrect = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final block = widget.block;
    final correctWords = block.correctOrder.split(' ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Título
            Row(
              children: [
                Icon(
                  Icons.sort,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ordena la frase',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 16),
            // Pista (traducción)
            Text(
              'Pista: ${block.hint}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            // Área de respuesta (palabras seleccionadas)
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 56),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                border: Border.all(
                  color: _hasAnswered
                      ? (_isCorrect ? Colors.green : Colors.red)
                      : theme.colorScheme.outlineVariant,
                  width: 2,
                  style: _isComplete ? BorderStyle.solid : BorderStyle.none,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(12),
              child: _selectedWords.isEmpty
                  ? Center(
                      child: Text(
                        'Toca las palabras de abajo en orden',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _selectedWords.asMap().entries.map((entry) {
                        final index = entry.key;
                        final word = entry.value;
                        return InkWell(
                          onTap: _hasAnswered ? null : () {
                            setState(() {
                              _selectedWords.removeAt(index);
                            });
                            if (_selectedWords.isNotEmpty &&
                                _selectedWords.length == correctWords.length) {
                              _checkAnswer();
                            }
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: theme.colorScheme.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              word,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 20),
            // Palabras del pool (desordenadas)
            if (!_hasAnswered)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _poolWords.map((word) {
                  final isSelected = _selectedWords.contains(word);
                  return InkWell(
                    onTap: isSelected ? null : () => _onWordTap(word, _poolWords.indexOf(word)),
                    borderRadius: BorderRadius.circular(8),
                    child: AnimatedOpacity(
                      opacity: isSelected ? 0.3 : 1.0,
                      duration: const Duration(milliseconds: 150),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: theme.colorScheme.outline,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          word,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            // Feedback
            if (_hasAnswered) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isCorrect
                      ? Colors.green.withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _isCorrect ? Icons.check_circle : Icons.info,
                      color: _isCorrect ? Colors.green : Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isCorrect ? '¡Correcto!' : 'La frase correcta es:',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _isCorrect ? Colors.green : Colors.orange,
                            ),
                          ),
                          if (!_isCorrect)
                            Text(
                              block.correctOrder,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (block.explanation != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              block.explanation!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: const Text('Intentar de nuevo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
