import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import '../models/product_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ProductApi {
  ProductApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _host = 'dummyjson.com';
  static const _timeout = Duration(seconds: 10);

  /// GET /products?limit=20&skip=0
  Future<ProductPage> getProducts({int limit = 20, int skip = 0}) async {
    final uri = Uri.https(_host, '/products', {'limit': '$limit', 'skip': '$skip'});
    return _parse(await _get(uri), ProductPage.fromJson);
  }

  /// GET /products/{id}
  Future<Product> getProduct(int id) async {
    final uri = Uri.https(_host, '/products/$id');
    return _parse(await _get(uri), Product.fromJson);
  }


  Future<ProductPage> search(String query, {int? delayMs}) async {
    final uri = Uri.https(_host, '/products/search', {
      'q': query,
      if (delayMs != null) 'delay': '$delayMs',
    });
    return _parse(await _get(uri), ProductPage.fromJson);
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('The server is taking too long to answer. Please try again.');
    } on http.ClientException {
      throw const ApiException('No connection. Check your internet and try again.');
    }

    if (response.statusCode == 404) {
      throw const ApiException('This item was not found.');
    }
    if (response.statusCode != 200) {
      throw ApiException('The server answered ${response.statusCode}. Please try again later.');
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object');
      }
      return decoded;
    } on FormatException {
      throw const ApiException('The server sent data the app could not read.');
    }
  }

  T _parse<T>(Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJson) {
    try {
      return fromJson(json);
    } on TypeError {
      throw const ApiException('The server sent data in an unexpected format.');
    }
  }
}
