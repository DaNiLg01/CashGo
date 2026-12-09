import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ===== ТЕСТ 1: MaterialApp отображается =====
  testWidgets('MaterialApp отображается без ошибок', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('Тест'),
        ),
      ),
    );

    expect(find.text('Тест'), findsOneWidget);
  });

  // ===== ТЕСТ 2: Кнопка с setState =====
  testWidgets('Кнопка увеличивает счётчик после нажатия', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _CounterWidget(),
        ),
      ),
    );

    expect(find.text('Счётчик: 0'), findsOneWidget);

    await tester.tap(find.text('Нажать'));
    await tester.pump();

    expect(find.text('Счётчик: 1'), findsOneWidget);
  });

  // ===== ТЕСТ 3: Диалог открывается =====
  testWidgets('Диалог AlertDialog отображается после нажатия', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const AlertDialog(
                  title: Text('Тестовый диалог'),
                ),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();

    expect(find.text('Тестовый диалог'), findsOneWidget);
  });
}

// Вспомогательный виджет с setState
class _CounterWidget extends StatefulWidget {
  @override
  State<_CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<_CounterWidget> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Счётчик: $_counter'),
        ElevatedButton(
          onPressed: () => setState(() => _counter++),
          child: const Text('Нажать'),
        ),
      ],
    );
  }
}