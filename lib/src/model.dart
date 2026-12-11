import 'package:flutter/widgets.dart';

import 'data.dart';
import 'repository.dart';

int _seq = 0;

String nextId(String prefix) =>
    '$prefix${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${_seq++}';

class AppModel extends ChangeNotifier {
  AppModel(this._repo, this.snapshot);

  final Repository _repo;
  Snapshot snapshot;

  static Future<AppModel> open(Repository repo) async {
    return AppModel(repo, await repo.load());
  }

  Group? group(String id) => snapshot.find(id);

  String? youId(String groupId) => snapshot.you[groupId.toUpperCase()];

  Future<void> _persist() async {
    await _repo.save(snapshot);
    notifyListeners();
  }

  Future<Group> createGroup({
    required String title,
    required String yourName,
    required String neighborsRaw,
  }) async {
    final you = Member(id: nextId('m'), name: yourName.trim());
    final neighbors = [
      for (final name in parseNeighborNames(neighborsRaw, you.name))
        Member(id: nextId('m'), name: name),
    ];
    final group = Group(
      id: newGroupCode(snapshot.groups.map((item) => item.id)),
      title: title.trim().isEmpty ? 'Группа' : title.trim(),
      members: [you, ...neighbors],
    );
    snapshot.groups.add(group);
    snapshot.you[group.id] = you.id;
    await _persist();
    return group;
  }

  /// `error` пустой, если вход выполнен. Тогда `groupId` — код открытой группы.
  Future<({String? groupId, String error})> join(
      {required String rawCode, required String name}) async {
    final code = extractCode(rawCode);
    if (code == null) return (groupId: null, error: 'Укажите код приглашения.');
    final group = snapshot.find(code);
    if (group == null) {
      return (
        groupId: null,
        error:
            'Группа с таким кодом не найдена. Код открывает группу на том устройстве, где её создали.',
      );
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty) return (groupId: null, error: 'Укажите имя.');
    if (trimmed.length > 40)
      return (groupId: null, error: 'Имя не длиннее 40 символов.');

    Member? member;
    for (final item in group.members) {
      if (item.name.toLowerCase() == trimmed.toLowerCase()) {
        member = item;
        break;
      }
    }
    if (member == null) {
      member = Member(id: nextId('m'), name: trimmed);
      group.members.add(member);
    }
    snapshot.you[group.id] = member.id;
    await _persist();
    return (groupId: group.id, error: '');
  }

  Future<String> addExpense({
    required String groupId,
    required String amountRaw,
    required String note,
    required String payerId,
    required Set<String> memberIds,
  }) async {
    final group = snapshot.find(groupId);
    if (group == null) return 'Группа не найдена.';
    final amount = int.tryParse(amountRaw.trim());
    if (amount == null || amount <= 0) return 'Укажите сумму больше нуля.';
    if (amount > 10000000) return 'Сумма слишком большая.';
    if (!splitMakesSense(memberIds, payerId)) {
      return 'Отметьте человека, с которым делится сумма. Одна только отметка плательщика долг не создаёт.';
    }
    group.expenses.add(
      Expense(
        id: nextId('e'),
        amount: amount,
        note: note.trim(),
        payerId: payerId,
        memberIds: [
          for (final member in group.members)
            if (memberIds.contains(member.id)) member.id,
        ],
      ),
    );
    await _persist();
    return '';
  }

  Future<void> settle(String groupId, Debt debt) async {
    final group = snapshot.find(groupId);
    if (group == null || debt.amount <= 0) return;
    group.settlements.add(
      Settlement(
        id: nextId('s'),
        fromId: debt.fromId,
        toId: debt.toId,
        amount: debt.amount,
      ),
    );
    await _persist();
  }
}

class AppScope extends InheritedNotifier<AppModel> {
  const AppScope({required AppModel model, required super.child, super.key})
      : super(notifier: model);

  static AppModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не найден');
    return scope!.notifier!;
  }
}
