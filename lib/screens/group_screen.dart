import 'package:flutter/material.dart';

import 'balance_screen.dart';
import 'expense_screen.dart';

class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key, required this.title, required this.yourName});

  final String title;
  final String yourName;

  @override
  Widget build(BuildContext context) {
    const members = ['Аня', 'Иван', 'Маша'];
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Участники', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final member in members)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline),
              title: Text(member == 'Аня' ? yourName : member),
            ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExpenseScreen(groupTitle: title),
                ),
              );
            },
            child: const Text('Новая трата'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BalanceScreen(groupTitle: title),
                ),
              );
            },
            child: const Text('Баланс группы'),
          ),
        ],
      ),
    );
  }
}
