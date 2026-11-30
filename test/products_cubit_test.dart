import 'package:flutter_lab11/cubit/products_cubit.dart';
import 'package:flutter_lab11/data/product_api.dart';
import 'package:flutter_lab11/models/product.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';

import 'test_helpers.dart';

void main() {
  // A "fake" ProductApi: the real class with a MockClient inside, so no network.
  ProductApi apiReturning(String body, [int status = 200]) =>
      ProductApi(client: MockClient((_) async => jsonResponse(body, status)));

  blocTest<ProductsCubit, ProductsState>(
    'load() success emits [Loading, Loaded]',
    build: () => ProductsCubit(apiReturning(pageJson([productMap()], total: 194))),
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<ProductsLoading>(),
      isA<ProductsLoaded>().having((s) => s.total, 'total', 194),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'load() failure emits [Loading, Error]',
    build: () => ProductsCubit(apiReturning('{"message": "boom"}', 500)),
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsError>()],
  );

  group('loadMore()', () {
    late int requests;
    late Uri lastRequest;

    ProductApi countingApi() => ProductApi(
          client: MockClient((request) async {
            requests++;
            lastRequest = request.url;
            return jsonResponse(pageJson([productMap(id: 2)], total: 3, skip: 1));
          }),
        );

    setUp(() => requests = 0);

    blocTest<ProductsCubit, ProductsState>(
      'appends the next page, asking with skip = products.length',
      build: () => ProductsCubit(countingApi()),
      seed: () => ProductsLoaded([_product(1)], total: 3),
      act: (cubit) => cubit.loadMore(),
      expect: () => [
        isA<ProductsLoaded>().having((s) => s.isLoadingMore, 'isLoadingMore', true),
        isA<ProductsLoaded>().having((s) => s.products.map((p) => p.id), 'ids', [1, 2]),
      ],
      verify: (_) => expect(lastRequest.queryParameters['skip'], '1'),
    );

    blocTest<ProductsCubit, ProductsState>(
      'a second tap while loading sends no second request',
      build: () => ProductsCubit(countingApi()),
      seed: () => ProductsLoaded([_product(1)], total: 3),
      act: (cubit) async {
        final first = cubit.loadMore();
        final second = cubit.loadMore(); // returns at once: already loading
        await Future.wait([first, second]);
      },
      verify: (_) => expect(requests, 1),
    );
  });
}

Product _product(int id) => Product.fromJson(productMap(id: id));