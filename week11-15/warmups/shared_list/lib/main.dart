import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => ItemsModel(FakeItemsRepository())..load(),
    child: const MaterialApp(home: ItemsPage()),
  ),
);

enum Scenario { data, fail, empty }

abstract interface class ItemsRepository {
  Future<List<String>> fetch(Scenario scenario);
}

class FakeItemsRepository implements ItemsRepository {
  @override
  Future<List<String>> fetch(Scenario scenario) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return switch (scenario) {
      Scenario.data => const ['Aida', 'Daniyar'],
      Scenario.fail => throw const ItemsUnavailable(),
      Scenario.empty => const [],
    };
  }
}

class ItemsUnavailable implements Exception {
  const ItemsUnavailable();
}

sealed class ItemsState {
  const ItemsState();
}

class Loading extends ItemsState {
  const Loading();
}

class Failed extends ItemsState {
  const Failed();
}

class Empty extends ItemsState {
  const Empty();
}

class Loaded extends ItemsState {
  const Loaded(this.items);
  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repository);

  final ItemsRepository _repository;
  ItemsState _state = const Loading();
  ItemsState get state => _state;
  int _request = 0;

  Future<void> load([Scenario scenario = Scenario.data]) async {
    final request = ++_request;
    _state = const Loading();
    notifyListeners();

    final ItemsState result;
    try {
      final items = await _repository.fetch(scenario);
      result = items.isEmpty ? const Empty() : Loaded(items);
    } on ItemsUnavailable {
      if (request == _request) {
        _state = const Failed();
        notifyListeners();
      }
      return;
    }
    if (request != _request) return;
    _state = result;
    notifyListeners();
  }

  @override
  void dispose() {
    _request++;
    super.dispose();
  }
}

class ItemsPage extends StatelessWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Users'),
      actions: [
        TextButton(
          onPressed: () => context.read<ItemsModel>().load(Scenario.fail),
          child: const Text('Simulate error'),
        ),
        TextButton(
          onPressed: () => context.read<ItemsModel>().load(Scenario.empty),
          child: const Text('Empty'),
        ),
        TextButton(
          onPressed: () => context.read<ItemsModel>().load(),
          child: const Text('Load'),
        ),
      ],
    ),
    body: switch (context.watch<ItemsModel>().state) {
      Loading() => const Center(child: CircularProgressIndicator()),
      Failed() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load users'),
            ElevatedButton(
              onPressed: () => context.read<ItemsModel>().load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      Empty() => const Center(child: Text('No users')),
      Loaded(:final items) => ListView(
        children: [for (final item in items) ListTile(title: Text(item))],
      ),
    },
  );
}
