import 'package:flutter/material.dart';

import 'screens/start_screen.dart';

void main() {
  runApp(const PorovnuApp());
}

class PorovnuApp extends StatelessWidget {
  const PorovnuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Поровну',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0E6B67)),
        useMaterial3: true,
      ),
      home: const StartScreen(),
    );
  }
}
