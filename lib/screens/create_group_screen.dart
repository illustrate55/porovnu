import 'package:flutter/material.dart';

import 'group_screen.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _title = TextEditingController();
  final _name = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новая группа')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Название',
              hintText: 'Квартира 12',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Ваше имя'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              final title = _title.text.trim().isEmpty
                  ? 'Квартира 12'
                  : _title.text.trim();
              final name = _name.text.trim().isEmpty ? 'Аня' : _name.text.trim();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GroupScreen(title: title, yourName: name),
                ),
              );
            },
            child: const Text('Создать'),
          ),
        ],
      ),
    );
  }
}
