import 'package:flutter/material.dart';

class MultiTranslationScreen extends StatelessWidget {
  const MultiTranslationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Traducciones múltiples')),
      body: const Center(child: Text('Próximamente: tarjetas con varias respuestas correctas')),
    );
  }
}
