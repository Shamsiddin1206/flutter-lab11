import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;


/// The saved real response from https://dummyjson.com/products/1
String fixtureProduct() => File('test/fixtures/product.json').readAsStringSync();

Map<String, dynamic> productMap({int id = 1, String title = 'Test product'}) => {
      'id': id,
      'title': title,
      'price': 10, // an int on purpose: the model must still give a double
      'rating': 4.5,
      'thumbnail': 'https://example.com/$id.png',
      'dimensions': {'width': 1, 'height': 2.5, 'depth': 3},
    };

String pageJson(List<Map<String, dynamic>> products, {int? total, int skip = 0}) => jsonEncode({
      'products': products,
      'total': total ?? products.length,
      'skip': skip,
      'limit': products.length,
    });

http.Response jsonResponse(String body, [int status = 200]) => http.Response(
      body,
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
