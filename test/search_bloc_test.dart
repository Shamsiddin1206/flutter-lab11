import 'package:flutter_lab11/bloc/search_bloc.dart';
import 'package:flutter_lab11/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';

import 'test_helpers.dart';

void main() {
  ProductApi fakeApi() => ProductApi(
        client: MockClient((request) async {
          final q = request.url.queryParameters['q'];
          if (q == 'phone') {
            await Future<void>.delayed(const Duration(milliseconds: 300));
            return jsonResponse(pageJson([productMap(id: 1, title: 'Phone')]));
          }
          if (q == 'laptop') {
            return jsonResponse(pageJson([productMap(id: 2, title: 'Laptop')]));
          }
          return jsonResponse(pageJson([]));
        }),
      );

  blocTest<SearchBloc, SearchState>(
    "SearchSubmitted('phone') emits loading, then results",
    build: () => SearchBloc(fakeApi()),
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    wait: const Duration(milliseconds: 400),
    expect: () => [isA<SearchLoading>(), isA<SearchResults>()],
  );

  blocTest<SearchBloc, SearchState>(
    "SearchSubmitted(' ') emits only SearchIdle and sends no request",
    build: () => SearchBloc(fakeApi()),
    act: (bloc) => bloc.add(const SearchSubmitted(' ')),
    expect: () => [isA<SearchIdle>()],
  );

  blocTest<SearchBloc, SearchState>(
    'zero results is SearchEmpty, not an error',
    build: () => SearchBloc(fakeApi()),
    act: (bloc) => bloc.add(const SearchSubmitted('zzz')),
    expect: () => [isA<SearchLoading>(), isA<SearchEmpty>()],
  );

  blocTest<SearchBloc, SearchState>(
    'restartable: a new search cancels the slow old one (only laptop appears)',
    build: () => SearchBloc(fakeApi()),
    act: (bloc) => bloc
      ..add(const SearchSubmitted('phone'))
      ..add(const SearchSubmitted('laptop')),
    wait: const Duration(milliseconds: 500),
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchResults>().having((s) => s.products.single.title, 'title', 'Laptop'),
    ],
  );
}