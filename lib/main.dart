import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const Catalog(),
  ),
);

class Catalog extends StatefulWidget {
  final Dio? client;
  final ImageProvider Function(String)? imageProvider;
  const Catalog({super.key, this.client, this.imageProvider});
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
    final shown = products
        .where(
          (p) => cart
              ? counts.containsKey(p['id'])
              : filter == 'All' || p['category'] == filter,
        )
        .toList();
    final total = shown.fold<int>(
      0,
      (s, p) => s + price(p) * (counts[p['id']] ?? 0),
    );
    final number = counts.values.fold<int>(0, (a, b) => a + b);
    Widget photo(dynamic p) => Image(
      image:
          widget.imageProvider?.call(p['thumbnail']) ??
          NetworkImage(p['thumbnail']),
      fit: BoxFit.contain,
      errorBuilder: (_, e, s) => const Center(child: Text('Photo unavailable')),
    );
    Widget plus(dynamic p) => IconButton.filled(
      style: IconButton.styleFrom(backgroundColor: forest),
      onPressed: () => change(p['id'], 1),
      icon: const Icon(Icons.add, size: 19),
    );
    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        backgroundColor: paper,
        centerTitle: false,
        title: const Text(
          'Forma',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: -1.4,
            fontSize: 29,
            color: forest,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => cart = !cart),
            icon: Icon(cart ? Icons.arrow_back : Icons.shopping_bag_outlined),
            label: Text(cart ? 'Browse' : 'Cart ($number)'),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
        children: [
          Text(cart ? 'Your bag' : 'Shop the collection', style: headline),
          if (busy)
            const LinearProgressIndicator()
          else if (products.isEmpty)
            FilledButton(
              onPressed: load,
              child: const Text('Retry loading products'),
            )
          else if (!cart) ...[
            DropdownButton<String>(
              isExpanded: true,
              value: filter,
              items: {
                'All',
                ...products.map((p) => p['category'] as String),
              }.map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
              onChanged: (v) => setState(() => filter = v!),
            ),
            const SizedBox(height: 10),
            GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: shown.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisExtent: 254,
                mainAxisSpacing: 14,
                crossAxisSpacing: 12,
              ),
              itemBuilder: (context, i) {
                final p = shown[i];
                return Container(
                  decoration: box,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                          color: const Color(0xffeeeae2),
                          padding: const EdgeInsets.all(6),
                          child: photo(p),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 10, 0),
                        child: SizedBox(
                          height: 42,
                          child: Text(
                            p['title'],
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.25,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 12,
                          right: 6,
                          bottom: 6,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                money(price(p)),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: forest,
                                ),
                              ),
                            ),
                            plus(p),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ] else if (counts.isEmpty)
            const Text('Cart is empty')
          else ...[
            const SizedBox(height: 18),
            for (final p in shown)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: box,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    SizedBox(width: 96, height: 100, child: photo(p)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['title'],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(money(price(p) * counts[p['id']]!)),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => change(p['id'], -1),
                                icon: const Icon(Icons.remove),
                              ),
                              Text("${counts[p['id']]}"),
                              plus(p),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            summary(total, number),
            const SizedBox(height: 18),
            action('Checkout', () async {
              final ok = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => Checkout(total, number)),
              );
              if (mounted && ok == true)
                setState(() {
                  counts.clear();
                  cart = false;
                });
            }),
          ],
        ],
      ),
    );
  }
}

const forest = Color(0xff19483c), paper = Color(0xfff8f7f2);
const headline = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 26,
  letterSpacing: -0.9,
  color: forest,
);
final box = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(18),
);
int price(dynamic p) => ((p['price'] as num) * 100).round();
String money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';
Widget action(String label, VoidCallback fn) => FilledButton(
  style: FilledButton.styleFrom(
    backgroundColor: forest,
    minimumSize: const Size.fromHeight(54),
  ),
  onPressed: fn,
  child: Text(
    label,
    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
  ),
);
Widget summary(int total, int number) => Container(
  decoration: box,
  padding: const EdgeInsets.all(19),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text('Subtotal ($number)'), Text(money(total))],
      ),
      const SizedBox(height: 10),
      const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text('Standard shipping'), Text('Free')],
      ),
      const Divider(height: 30),
      Text(
        'Total USD ${(total / 100).toStringAsFixed(2)}',
        style: const TextStyle(
          fontSize: 19,
          color: forest,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  ),
);

class Checkout extends StatefulWidget {
  final int total, count;
  const Checkout(this.total, this.count, {super.key});
  @override
  State<Checkout> createState() => _Checkout();
}

class _Checkout extends State<Checkout> {
  bool card = true, complete = false;
  String address = '', name = '', error = '';
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !complete,
    child: Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        backgroundColor: paper,
        automaticallyImplyLeading: !complete,
        title: const Text('Forma   /   Checkout'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(21),
        children: [
          if (complete) ...[
            const SizedBox(height: 100),
            const Icon(Icons.check_circle_rounded, color: forest, size: 84),
            const SizedBox(height: 24),
            const Text(
              'Demo order complete',
              textAlign: TextAlign.center,
              style: headline,
            ),
            const SizedBox(height: 16),
            const Text(
              'No payment was taken or order sent.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 26),
            summary(widget.total, widget.count),
            const SizedBox(height: 24),
            action('Continue shopping', () => Navigator.pop(context, true)),
          ] else ...[
            const Text('Delivery', style: headline),
            const SizedBox(height: 12),
            for (final label in ['Full name', 'Delivery address'])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  maxLength: 120,
                  onChanged: (s) {
                    if (error.isNotEmpty) setState(() => error = '');
                    if (label == 'Full name') {
                      name = s;
                    } else {
                      address = s;
                    }
                  },
                  decoration: InputDecoration(
                    counterText: '',
                    labelText: label,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text('Payment method', style: headline),
            const SizedBox(height: 10),
            for (final pick in [true, false])
              Container(
                decoration: box.copyWith(
                  border: Border.all(
                    color: card == pick ? forest : Colors.transparent,
                  ),
                ),
                margin: const EdgeInsets.only(bottom: 8),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    onTap: () => setState(() => card = pick),
                    leading: Icon(
                      pick ? Icons.credit_card : Icons.local_shipping_outlined,
                    ),
                    title: Text(
                      pick ? 'Test card  ••••  4242' : 'Cash on delivery',
                    ),
                    trailing: Icon(
                      card == pick
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: forest,
                    ),
                  ),
                ),
              ),
            const Text(
              'Demo checkout only. Use sample details.',
              style: TextStyle(color: Colors.blueGrey),
            ),
            const SizedBox(height: 16),
            summary(widget.total, widget.count),
            if (error.isNotEmpty)
              Text(error, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            action(
              card ? 'Simulate payment' : 'Place demo order',
              () => setState(() {
                if (name.trim().length < 2 || address.trim().length < 6) {
                  error = 'Enter a name and delivery address.';
                } else {
                  complete = true;
                }
              }),
            ),
          ],
        ],
      ),
    ),
  );
}
