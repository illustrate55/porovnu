import 'package:flutter_test/flutter_test.dart';
import 'package:porovnu/main.dart';

void main() {
  testWidgets('На старте есть создание группы и вход по ссылке', (tester) async {
    await tester.pumpWidget(const PorovnuApp());

    expect(find.text('Поровну'), findsOneWidget);
    expect(find.text('Создать группу'), findsOneWidget);
    expect(find.text('Войти по ссылке'), findsOneWidget);
  });
}
