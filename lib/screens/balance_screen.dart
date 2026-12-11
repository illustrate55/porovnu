import 'package:flutter/material.dart';

import '../src/data.dart';
import '../src/model.dart';

class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final group = model.group(groupId);
    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Баланс группы')),
        body: const Center(child: Text('Группа не найдена.')),
      );
    }
    final youId = model.youId(group.id);
    final debts = debtsOf(group);
    final yours = [
      for (final debt in debts)
        if (debt.fromId == youId) debt
    ];
    final others = [
      for (final debt in debts)
        if (debt.fromId != youId) debt
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Баланс группы')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(group.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Text('Ваш долг', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (yours.isEmpty)
            const Text('Вы никому не должны.')
          else
            for (final debt in yours) ...[
              Text(
                yourDebtLine(group.nameOf(debt.toId), debt.amount),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final note in debt.notes)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(note),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => _confirm(context, model, group.id, debt),
                child: const Text('Отметить расчёт'),
              ),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 8),
          Text('Долги других участников',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (others.isEmpty)
            const Text('Таких долгов сейчас нет.')
          else
            for (final debt in others)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(otherDebtLine(group.nameOf(debt.fromId),
                    group.nameOf(debt.toId), debt.amount)),
                subtitle: const Text('Долг другого участника'),
              ),
        ],
      ),
    );
  }

  Future<void> _confirm(
      BuildContext context, AppModel model, String groupId, Debt debt) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Отметить расчёт?'),
        content: Text(
          'Деньги переводятся в приложении банка. Здесь фиксируется только факт расчёта на ${formatRub(debt.amount)}.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Отмена')),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Я перевёл')),
        ],
      ),
    );
    if (accepted != true) return;
    await model.settle(groupId, debt);
  }
}
