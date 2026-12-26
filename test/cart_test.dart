import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:store/main.dart';

void main() {
  testWidgets('filter and edit cart with exact cents', (t) async {
    final api = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: 200,
                data: {
                  'products': [
                    for (final i in [1, 2])
                      {
                        'id': i,
                        'title': 'Item $i',
                        'price': 3.25,
                        'category': 'Group $i',
                        'thumbnail': 'https://example.invalid/i.png',
                      },
                  ],
                },
              ),
            );
          },
        ),
      );
    await t.pumpWidget(MaterialApp(home: Catalog(client: api)));
    await t.pumpAndSettle();
    await t.tap(find.text('All'));
    await t.pumpAndSettle();
    await t.tap(find.text('Group 1').last);
    await t.pumpAndSettle();
    expect(find.text('Item 2'), findsNothing);
    for (int i = 0; i < 2; i++) {
      await t.tap(find.byIcon(Icons.add));
      await t.pump();
    }
    await t.tap(find.text('Cart (2)'));
    await t.pumpAndSettle();
    expect(find.text('Total USD 6.50'), findsOneWidget);
    for (int i = 0; i < 2; i++) {
      await t.tap(find.byIcon(Icons.remove));
      await t.pump();
    }
    expect(find.text('Cart is empty'), findsOneWidget);
  });
}
