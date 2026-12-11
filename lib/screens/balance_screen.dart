import 'package:flutter/material.dart';

class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key, required this.groupTitle});

  final String groupTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Баланс группы')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(groupTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Трата 1 200 ₽ разделена на троих, по 400 ₽ с каждого.'),
          const SizedBox(height: 16),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Вы должны Ивану 400 ₽'),
            subtitle: Text('Ваш долг'),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Маша должна Ивану 400 ₽'),
            subtitle: Text('Долг другого участника'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Отметить расчёт?'),
                  content: const Text(
                    'Деньги переводятся в приложении банка. Здесь фиксируется только факт расчёта.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Отмена'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Я перевёл'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Отметить расчёт с Иваном'),
          ),
        ],
      ),
    );
  }
}
