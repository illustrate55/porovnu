import 'package:flutter/material.dart';

import 'group_screen.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход по ссылке')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Сосед открывает приглашение и указывает только имя. Аккаунт не нужен.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _code,
            decoration: const InputDecoration(labelText: 'Код или ссылка'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Ваше имя'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              final name = _name.text.trim().isEmpty ? 'Аня' : _name.text.trim();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GroupScreen(title: 'Квартира 12', yourName: name),
                ),
              );
            },
            child: const Text('Войти'),
          ),
        ],
      ),
    );
  }
}
