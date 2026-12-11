import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porovnu/main.dart';
import 'package:porovnu/src/model.dart';
import 'package:porovnu/src/repository.dart';

Future<void> pumpApp(WidgetTester tester) async {
  final model = await AppModel.open(MemoryRepository());
  await tester.pumpWidget(PorovnuApp(model: model));
}

Future<void> createDemo(WidgetTester tester) async {
  await tester.tap(find.text('Создать группу'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('group-title')), 'Квартира 12');
  await tester.enterText(find.byKey(const Key('your-name')), 'Аня');
  await tester.enterText(find.byKey(const Key('neighbors')), 'Иван, Маша');
  await tester.tap(find.text('Создать'));
  await tester.pumpAndSettle();
}

Future<void> addFood(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Новая трата'));
  await tester.tap(find.text('Новая трата'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('expense-amount')), '1200');
  await tester.enterText(find.byKey(const Key('expense-note')), 'Продукты');
  await tester
      .ensureVisible(find.widgetWithText(RadioListTile<String>, 'Иван'));
  await tester.tap(find.widgetWithText(RadioListTile<String>, 'Иван'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Сохранить'));
  await tester.tap(find.text('Сохранить'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('На старте есть создание группы и вход по ссылке',
      (tester) async {
    await pumpApp(tester);

    expect(find.text('Поровну'), findsOneWidget);
    expect(find.text('Создать группу'), findsOneWidget);
    expect(find.text('Войти по ссылке'), findsOneWidget);
  });

  testWidgets('пустое имя не создаёт группу', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Создать группу'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Создать'));
    await tester.pumpAndSettle();

    expect(find.text('Укажите ваше имя.'), findsOneWidget);
    expect(find.text('Новая группа'), findsOneWidget);
  });

  testWidgets('Иван вносит 1 200 ₽, Аня видит 400 ₽ и отмечает расчёт',
      (tester) async {
    await pumpApp(tester);
    await createDemo(tester);
    expect(find.text('Квартира 12'), findsWidgets);
    expect(find.text('Вы вошли как Аня'), findsOneWidget);

    await addFood(tester);
    expect(find.text('Продукты'), findsOneWidget);

    await tester.ensureVisible(find.text('Баланс группы'));
    await tester.tap(find.text('Баланс группы'));
    await tester.pumpAndSettle();

    expect(find.text('Вы должны Ивану 400\u00A0₽'), findsOneWidget);
    expect(find.text('Маша должна Ивану 400\u00A0₽'), findsOneWidget);
    expect(find.textContaining('/ 3 = '), findsOneWidget);

    await tester.ensureVisible(find.text('Отметить расчёт'));
    await tester.tap(find.text('Отметить расчёт'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Я перевёл'));
    await tester.pumpAndSettle();

    expect(find.text('Вы никому не должны.'), findsOneWidget);
    expect(find.text('Вы должны Ивану 400\u00A0₽'), findsNothing);
    expect(find.text('Маша должна Ивану 400\u00A0₽'), findsOneWidget);
  });

  testWidgets('сосед открывает группу по коду под своим именем',
      (tester) async {
    await pumpApp(tester);
    await createDemo(tester);
    await addFood(tester);
    await tester.ensureVisible(find.byKey(const Key('group-code')));
    final code = tester
        .widget<SelectableText>(find.byKey(const Key('group-code')))
        .data!;

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти по ссылке'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('join-code')), code);
    await tester.enterText(find.byKey(const Key('join-name')), 'Маша');
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();

    expect(find.text('Вы вошли как Маша'), findsOneWidget);
    await tester.tap(find.text('Баланс группы'));
    await tester.pumpAndSettle();
    expect(find.text('Вы должны Ивану 400\u00A0₽'), findsOneWidget);
    expect(find.text('Аня должна Ивану 400\u00A0₽'), findsOneWidget);
  });
}
