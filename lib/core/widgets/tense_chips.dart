import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_state.dart';
import '../../core/models/tense.dart';

class TenseChips extends StatelessWidget {
  const TenseChips({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: Tense.values.map((t) {
          final selected = app.selectedTenses.contains(t);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(tenseLabel(t)),
              selected: selected,
              onSelected: (_) => app.toggleTense(t),
            ),
          );
        }).toList(),
      ),
    );
  }
}
