import 'package:flutter_lab11/data/product_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'test_helpers.dart';

void main() {
  test('getProducts sends limit/skip and returns one product from the fixture', () async {
    late Uri requested;
    final client = MockClient((request) async {
      requested = request.url;
      // The fixture placed inside a page, like the real list endpoint.
      return jsonResponse('{"products": [${fixtureProduct()}], "total": 1, "skip": 0, "limit": 20}');
    });

    final page = await ProductApi(client: client).getProducts();

    expect(page.products, hasLength(1));
    expect(page.products.single.title, 'Essence Mascara Lash Princess');
    expect(requested.host, 'dummyjson.com');
    expect(requested.path, '/products');
    expect(requested.queryParameters, {'limit': '20', 'skip': '0'});
  });

  test('getProduct throws ApiException on 404', () async {
    final client = MockClient(
      (_) async => jsonResponse('{"message": "Product with id \'0\' not found"}', 404),
    );

    await expectLater(ProductApi(client: client).getProduct(0), throwsA(isA<ApiException>()));
  });

  test('a lost connection becomes an ApiException', () async {
    final client = MockClient((_) async => throw http.ClientException('Connection refused'));

    await expectLater(ProductApi(client: client).getProducts(), throwsA(isA<ApiException>()));
  });

  test('a body that is not JSON becomes an ApiException', () async {
    final client = MockClient((_) async => jsonResponse('<html>Bad gateway</html>'));

    await expectLater(ProductApi(client: client).search('phone'), throwsA(isA<ApiException>()));
  });
}
