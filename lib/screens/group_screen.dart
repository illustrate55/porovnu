import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../src/data.dart';
import '../src/model.dart';
import 'balance_screen.dart';
import 'expense_screen.dart';
import 'join_screen.dart';

class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final group = model.group(groupId);
    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Группа')),
        body: const Center(child: Text('Группа не найдена.')),
      );
    }
    final youId = model.youId(group.id);
    final you = youId == null ? null : group.member(youId);
    final yours = debtsOf(group)
        .where((debt) => debt.fromId == youId)
        .fold<int>(0, (sum, debt) => sum + debt.amount);

    return Scaffold(
      appBar: AppBar(title: Text(group.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              you == null ? 'Имя не выбрано' : 'Вы вошли как ${you.name}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(yours == 0
                ? 'Ваш долг: ${formatRub(0)}'
                : 'Ваш долг: ${formatRub(yours)}'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => ExpenseScreen(groupId: group.id)),
                );
              },
              child: const Text('Новая трата'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => BalanceScreen(groupId: group.id)),
                );
              },
              child: const Text('Баланс группы'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<String>(
                    builder: (_) => JoinScreen(initialCode: group.id),
                  ),
                );
              },
              child: const Text('Открыть как другой участник'),
            ),
            const SizedBox(height: 20),
            Text('Код приглашения',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            SelectableText(
              group.id,
              key: const Key('group-code'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Код постоянный. Сосед вводит его в «Войти по ссылке» на этом устройстве.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: group.id));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Код скопирован')));
              },
              icon: const Icon(Icons.copy),
              label: const Text('Скопировать код'),
            ),
            const SizedBox(height: 20),
            Text('Участники', style: Theme.of(context).textTheme.titleMedium),
            for (final member in group.members)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(member.name),
              ),
            const SizedBox(height: 8),
            Text('Траты', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            if (group.expenses.isEmpty)
              const Text('Трат пока нет.')
            else
              for (final expense in group.expenses.reversed)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(expense.note.trim().isEmpty
                      ? 'Трата'
                      : expense.note.trim()),
                  subtitle:
                      Text('Плательщик: ${group.nameOf(expense.payerId)}'),
                  trailing: Text(formatRub(expense.amount)),
                ),
          ],
        ),
      ),
    );
  }
}
