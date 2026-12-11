import 'package:flutter/material.dart';

import '../src/model.dart';
import 'create_group_screen.dart';
import 'group_screen.dart';
import 'join_screen.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final groups = model.snapshot.groups;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 36),
            Text(
              'Поровну',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Общие траты соседей без регистрации',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const CreateGroupScreen()),
                );
              },
              child: const Text('Создать группу'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                final id = await Navigator.of(context).push<String>(
                  MaterialPageRoute<String>(builder: (_) => const JoinScreen()),
                );
                if (id == null || !context.mounted) return;
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => GroupScreen(groupId: id)),
                );
              },
              child: const Text('Войти по ссылке'),
            ),
            if (groups.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text('Группы на этом устройстве',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final group in groups)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(group.title),
                  subtitle: Text(_subtitle(model, group.id)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => GroupScreen(groupId: group.id)),
                    );
                  },
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _subtitle(AppModel model, String groupId) {
    final group = model.group(groupId);
    final you = group?.member(model.youId(groupId) ?? '');
    if (you == null) return groupId;
    return 'Вы: ${you.name}  ·  $groupId';
  }
}
