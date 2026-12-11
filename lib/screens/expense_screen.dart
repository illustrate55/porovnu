import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../src/data.dart';
import '../src/model.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key, required this.groupId});

  final String groupId;

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _selected = <String>{};
  String? _payerId;
  String? _error;
  var _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final model = AppScope.of(context);
    final group = model.group(widget.groupId);
    if (group == null || group.members.isEmpty) return;
    _ready = true;
    final you = model.youId(group.id);
    _payerId = group.member(you ?? '')?.id ?? group.members.first.id;
    _selected.addAll(group.members.map((member) => member.id));
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final payerId = _payerId;
    if (payerId == null) return;
    final model = AppScope.of(context);
    final error = await model.addExpense(
      groupId: widget.groupId,
      amountRaw: _amount.text,
      note: _note.text,
      payerId: payerId,
      memberIds: _selected,
    );
    if (!mounted) return;
    if (error.isNotEmpty) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final group = AppScope.of(context).group(widget.groupId);
    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Новая трата')),
        body: const Center(child: Text('Группа не найдена.')),
      );
    }
    final amount = int.tryParse(_amount.text.trim());
    final preview = splitPreview(
        amount, _selected.length, splitMakesSense(_selected, _payerId ?? ''));

    return Scaffold(
      appBar: AppBar(title: const Text('Новая трата')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            key: const Key('expense-amount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration:
                const InputDecoration(labelText: 'Сумма, ₽', hintText: '1200'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('expense-note'),
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
                labelText: 'Описание', hintText: 'Продукты'),
          ),
          const SizedBox(height: 16),
          Text('Кто заплатил', style: Theme.of(context).textTheme.titleSmall),
          RadioGroup<String>(
            groupValue: _payerId,
            onChanged: (value) => setState(() => _payerId = value ?? _payerId),
            child: Column(
              children: [
                for (final member in group.members)
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(member.name),
                    value: member.id,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text('На кого делить поровну',
              style: Theme.of(context).textTheme.titleSmall),
          for (final member in group.members)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(member.name),
              value: _selected.contains(member.id),
              onChanged: (checked) {
                setState(() {
                  if (checked ?? false) {
                    _selected.add(member.id);
                  } else {
                    _selected.remove(member.id);
                  }
                });
              },
            ),
          if (preview != null) ...[
            const SizedBox(height: 8),
            Text(preview),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Сохранить')),
        ],
      ),
    );
  }
}
