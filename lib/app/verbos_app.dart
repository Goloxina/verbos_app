import 'package:flutter/material.dart';
import '../features/home/home_screen.dart';

class VerbosApp extends StatelessWidget {
  const VerbosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Verbos ES',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.orange,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
