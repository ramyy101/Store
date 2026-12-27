part of 'main.dart';

int price(dynamic p) => ((p['price'] as num) * 100).round();
String money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

class ShoppingCart {
  final counts = <int, int>{};
  void change(int id, int n) {
    final q = (counts[id] ?? 0) + n;
    if (q <= 0) {
      counts.remove(id);
    } else {
      counts[id] = q;
    }
  }

  int get size => counts.values.fold(0, (a, b) => a + b);
  int total(Iterable products) => products.fold<int>(
    0,
    (sum, p) => sum + price(p) * (counts[p['id']] ?? 0),
  );
}
