part of 'main.dart';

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
  final bag = ShoppingCart();
  Map<int, int> get counts => bag.counts;
  late final api = widget.client ?? Dio();
  @override
  void dispose() {
    if (widget.client == null) api.close(force: true);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => busy = true);
    try {
      products = await CatalogService(api).fetch();
    } catch (_) {
      products = [];
    }
    if (mounted) setState(() => busy = false);
  }

  void change(int id, int n) => setState(() => bag.change(id, n));
  @override
  Widget build(BuildContext context) {
    final shown = products
        .where(
          (p) => cart
              ? counts.containsKey(p['id'])
              : filter == 'All' || p['category'] == filter,
        )
        .toList();
    final total = bag.total(shown);
    final number = bag.size;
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
