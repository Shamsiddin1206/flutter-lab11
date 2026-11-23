import 'dart:convert';

import 'package:flutter_lab11/models/product.dart';
import 'package:flutter_lab11/models/product_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  group('Product.fromJson', () {
    test('parses the saved real response', () {
      final json = jsonDecode(fixtureProduct()) as Map<String, dynamic>;

      final product = Product.fromJson(json);

      expect(product.title, 'Essence Mascara Lash Princess');
      expect(product.price, isA<double>());
      expect(product.price, 9.99);
      expect(product.tags, containsAll(<String>['beauty', 'mascara']));
      expect(product.reviews, hasLength(3));
      expect(product.reviews.first.date, isA<DateTime>());
      expect(product.dimensions.width, isA<double>());
    });

    test('missing brand and tags do not crash', () {
      // Hand-written: no brand, no tags, no reviews, and price is an int.
      final product = Product.fromJson(productMap());

      expect(product.brand, isNull); // nullable field
      expect(product.tags, isEmpty); // decision: missing tags -> empty list
      expect(product.reviews, isEmpty);
      expect(product.price, 10.0); // int 10 became a double
      expect(product.dimensions.depth, 3.0);
    });
  });

  test('ProductPage.fromJson reuses Product.fromJson', () {
    final json = jsonDecode(pageJson([productMap(id: 1), productMap(id: 2)], total: 194))
        as Map<String, dynamic>;

    final page = ProductPage.fromJson(json);

    expect(page.products.map((p) => p.id), [1, 2]);
    expect(page.total, 194);
    expect(page.skip, 0);
  });
}
