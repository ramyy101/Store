import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

part 'cart.dart';
part 'catalog.dart';
part 'catalog_service.dart';
part 'checkout.dart';
part 'components.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    home: const Catalog(),
  ),
);
