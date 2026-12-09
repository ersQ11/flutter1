import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(
  ChangeNotifierProvider(create: (_) => Counter(), child: const CounterApp()),
);

class Counter extends ChangeNotifier {
  int _value = 0;
  int get value => _value;

  void increment() {
    _value++;
    notifyListeners();
  }
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(home: CounterPage(isDetails: false));
}

class CounterPage extends StatelessWidget {
  const CounterPage({super.key, required this.isDetails});

  final bool isDetails;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<Counter>().value;
    return Scaffold(
      appBar: AppBar(title: Text(isDetails ? 'Counter details' : 'Counter')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Count: $count'),
            ElevatedButton(
              onPressed: () => context.read<Counter>().increment(),
              child: const Text('Increment'),
            ),
            if (!isDetails)
              TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => const CounterPage(isDetails: true),
                  ),
                ),
                child: const Text('Open details'),
              ),
          ],
        ),
      ),
    );
  }
}
