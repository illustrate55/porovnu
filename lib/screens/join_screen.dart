import 'package:flutter/material.dart';

import '../src/model.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key, this.initialCode});

  final String? initialCode;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  late final TextEditingController _code;
  final _name = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _code = TextEditingController(text: widget.initialCode ?? '');
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final model = AppScope.of(context);
    final result = await model.join(rawCode: _code.text, name: _name.text);
    if (!mounted) return;
    if (result.error.isNotEmpty) {
      setState(() => _error = result.error);
      return;
    }
    Navigator.of(context).pop(result.groupId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход по ссылке')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Аккаунт не нужен. Достаточно кода группы и имени.'),
          const SizedBox(height: 16),
          TextField(
            key: const Key('join-code'),
            controller: _code,
            decoration: const InputDecoration(labelText: 'Код или ссылка'),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('join-name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Ваше имя'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _submit, child: const Text('Войти')),
        ],
      ),
    );
  }
}
