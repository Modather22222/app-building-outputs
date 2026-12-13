import 'package:flutter/material.dart';

void main() {
  runApp(const GroceryListApp());
}

class GroceryListApp extends StatelessWidget {
  const GroceryListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grocery List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const GroceryListPage(),
    );
  }
}

class GroceryListPage extends StatefulWidget {
  const GroceryListPage({super.key});

  @override
  State<GroceryListPage> createState() => _GroceryListPageState();
}

class _Item {
  _Item(this.name);

  final String name;
  bool checked = false;
}

class _GroceryListPageState extends State<GroceryListPage> {
  final List<_Item> _items = <_Item>[];
  final TextEditingController _controller = TextEditingController();

  int get _remaining => _items.where((item) => !item.checked).length;

  void _addItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.add(_Item(text));
      _controller.clear();
    });
  }

  void _toggle(_Item item, bool? value) {
    setState(() => item.checked = value ?? false);
  }

  void _remove(_Item item) {
    setState(() => _items.remove(item));
  }

  void _clearChecked() {
    setState(() {
      _items.removeWhere((item) => item.checked);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery List'),
        actions: <Widget>[
          if (_items.any((item) => item.checked))
            TextButton(
              onPressed: _clearChecked,
              child: const Text('Clear checked'),
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addItem(),
                    decoration: const InputDecoration(
                      labelText: 'Add an item',
                      hintText: 'e.g. Bananas',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(child: _buildList(context)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              '$_remaining of ${_items.length} items left',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    if (_items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.shopping_cart_outlined,
                size: 56,
                color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 8),
            const Text('Your list is empty. Add an item above.'),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: _items.length,
      itemBuilder: (BuildContext context, int index) {
        final _Item item = _items[index];
        return CheckboxListTile(
          value: item.checked,
          onChanged: (bool? value) => _toggle(item, value),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            item.name,
            style: TextStyle(
              decoration:
                  item.checked ? TextDecoration.lineThrough : null,
              color: item.checked
                  ? Theme.of(context).colorScheme.outline
                  : null,
            ),
          ),
          secondary: IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Remove ${item.name}',
            onPressed: () => _remove(item),
          ),
        );
      },
    );
  }
}
