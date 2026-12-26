import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() => runApp(
  MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const Catalog(),
  ),
);

class Catalog extends StatefulWidget {
  final Dio? client;
  const Catalog({super.key, this.client});
  @override
  State<Catalog> createState() => _Catalog();
}

class _Catalog extends State<Catalog> {
  List products = [];
  String filter = 'All';
  bool cart = false, busy = true;
  final counts = <int, int>{};
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => busy = true);
    try {
      products =
          (await (widget.client ?? Dio())
                  .get('https://dummyjson.com/products?limit=100')
                  .timeout(const Duration(seconds: 15)))
              .data['products'];
    } catch (_) {
      products = [];
    }
    if (mounted) setState(() => busy = false);
  }

  void change(int id, int n) => setState(() {
    final q = (counts[id] ?? 0) + n;
    if (q <= 0) {
      counts.remove(id);
    } else {
      counts[id] = q;
    }
  });
  @override
  Widget build(BuildContext context) {
    final shown = products.where(
      (p) => cart
          ? counts.containsKey(p['id'])
          : filter == 'All' || p['category'] == filter,
    );
    final cents = shown.fold<int>(
      0,
      (sum, p) =>
          sum + ((p['price'] as num) * 100).round() * (counts[p['id']] ?? 0),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(cart ? 'Your cart' : 'Products'),
        actions: [
          TextButton(
            onPressed: () => setState(() => cart = !cart),
            child: Text(
              cart
                  ? 'Browse'
                  : 'Cart (${counts.values.fold<int>(0, (a, b) => a + b)})',
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          if (busy)
            const LinearProgressIndicator()
          else if (products.isEmpty)
            FilledButton(
              onPressed: load,
              child: const Text('Retry loading products'),
            )
          else if (!cart)
            DropdownButton<String>(
              value: filter,
              items: {
                'All',
                ...products.map((p) => p['category'] as String),
              }.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (s) => setState(() => filter = s!),
            )
          else
            Text(
              counts.isEmpty
                  ? 'Cart is empty'
                  : 'Total USD ${(cents / 100).toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          for (final p in shown)
            Card(
              child: ListTile(
                leading: Image.network(
                  p['thumbnail'],
                  width: 44,
                  errorBuilder: (_, _, _) => const Icon(Icons.shopping_bag),
                ),
                title: Text(p['title']),
                subtitle: Text("USD ${p['price']}"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (counts.containsKey(p['id'])) ...[
                      IconButton(
                        onPressed: () => change(p['id'], -1),
                        icon: const Icon(Icons.remove),
                      ),
                      Text("${counts[p['id']]}"),
                    ],
                    IconButton(
                      onPressed: () => change(p['id'], 1),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
