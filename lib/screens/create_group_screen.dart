import 'package:flutter/material.dart';

import '../src/model.dart';
import 'group_screen.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _title = TextEditingController();
  final _name = TextEditingController();
  final _neighbors = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _name.dispose();
    _neighbors.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Укажите ваше имя.');
      return;
    }
    if (name.length > 40) {
      setState(() => _error = 'Имя не длиннее 40 символов.');
      return;
    }
    final model = AppScope.of(context);
    final group = await model.createGroup(
      title: _title.text,
      yourName: name,
      neighborsRaw: _neighbors.text,
    );
    if (!mounted) return;
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => GroupScreen(groupId: group.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новая группа')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            key: const Key('group-title'),
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Название',
              hintText: 'Квартира 12',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('your-name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Ваше имя'),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('neighbors'),
            controller: _neighbors,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Соседи',
              hintText: 'Иван, Маша',
              helperText: 'Имена через запятую. Аккаунт никому не нужен.',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _submit, child: const Text('Создать')),
        ],
      ),
    );
  }
}
