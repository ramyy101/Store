part of 'main.dart';

class CatalogService {
  final Dio client;
  CatalogService(this.client);
  Future<List> fetch() async {
    final response = await client
        .get('https://dummyjson.com/products?limit=100')
        .timeout(const Duration(seconds: 15));
    return validateProducts(response.data['products']);
  }
}

List validateProducts(Object? input) {
  if (input is! List) throw const FormatException();
  final ids = <int>{};
  return input.where((p) {
    if (p is! Map || p['id'] is! int || p['id'] <= 0) return false;
    final amount = p['price'];
    if (amount is! num || !amount.isFinite || amount < 0 || amount > 100000000)
      return false;
    for (final k in ['title', 'category', 'thumbnail']) {
      if (p[k] is! String || (p[k] as String).trim().isEmpty) return false;
    }
    final url = Uri.tryParse(p['thumbnail']);
    return url != null &&
        url.scheme == 'https' &&
        url.host.isNotEmpty &&
        ids.add(p['id']);
  }).toList();
}
