import 'package:flutter/material.dart';

import 'screens/start_screen.dart';
import 'src/model.dart';
import 'src/repository.dart';

Future<Repository> _openRepository() async {
  try {
    return await PrefsRepository.open();
  } catch (_) {
    return MemoryRepository();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final model = await AppModel.open(await _openRepository());
  runApp(PorovnuApp(model: model));
}

class PorovnuApp extends StatelessWidget {
  const PorovnuApp({super.key, required this.model});

  final AppModel model;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      model: model,
      child: MaterialApp(
        title: 'Поровну',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0E6B67)),
          useMaterial3: true,
        ),
        home: const StartScreen(),
      ),
    );
  }
}
