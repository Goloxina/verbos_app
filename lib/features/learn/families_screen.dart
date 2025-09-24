import 'package:flutter/material.dart';

class FamiliesScreen extends StatelessWidget {
  const FamiliesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Familias léxicas')),
      body: const Center(child: Text('Próximamente: prefijos/sufijos y familias')),
    );
  }
}
