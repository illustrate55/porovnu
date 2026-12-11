import 'package:flutter/material.dart';

import 'balance_screen.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key, required this.groupTitle});

  final String groupTitle;

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final _amount = TextEditingController(text: '1200');
  final _note = TextEditingController(text: 'Продукты');
  String _payer = 'Иван';
  final _selected = <String>{'Аня', 'Иван', 'Маша'};

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новая трата')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Сумма, ₽'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'Описание'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _payer,
            decoration: const InputDecoration(labelText: 'Кто заплатил'),
            items: const [
              DropdownMenuItem(value: 'Аня', child: Text('Аня')),
              DropdownMenuItem(value: 'Иван', child: Text('Иван')),
              DropdownMenuItem(value: 'Маша', child: Text('Маша')),
            ],
            onChanged: (value) => setState(() => _payer = value ?? _payer),
          ),
          const SizedBox(height: 16),
          Text('На кого делить поровну', style: Theme.of(context).textTheme.titleSmall),
          for (final name in const ['Аня', 'Иван', 'Маша'])
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(name),
              value: _selected.contains(name),
              onChanged: (checked) {
                setState(() {
                  if (checked ?? false) {
                    _selected.add(name);
                  } else {
                    _selected.remove(name);
                  }
                });
              },
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _selected.isEmpty
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BalanceScreen(groupTitle: widget.groupTitle),
                      ),
                    );
                  },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}
