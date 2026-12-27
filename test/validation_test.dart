import 'package:flutter_test/flutter_test.dart';
import 'package:store/main.dart';

void main() {
  test('Catalog ignores duplicate, negative and malformed products', () {
    final p = {
      'id': 1,
      'price': 0.29,
      'title': 'Chair',
      'category': 'Home',
      'thumbnail': 'https://example.com/1.png',
    };
    final rows = validateProducts([
      null,
      {...p, 'price': -1},
      {...p, 'thumbnail': 'file:///x'},
      p,
      p,
    ]);
    expect(rows, [p]);
    final cart = ShoppingCart()..change(1, 3);
    expect(cart.total(rows), 87);
    cart.change(1, -4);
    expect(cart.size, 0);
  });
}
