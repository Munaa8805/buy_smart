import 'dart:convert';

import 'package:buy_smart/data/api_client.dart';
import 'package:buy_smart/data/api_product_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A product as the API sends it, with [changes] applied.
Map<String, dynamic> _json([Map<String, dynamic> changes = const {}]) => {
  '_id': '6b3187c641b080846c2a6dbd',
  'name': 'Apple AirPods',
  'sku': 'AUD-AIRPODS-3',
  'brand': 'Apple',
  'category': 'Audio',
  'description': 'Wireless earbuds.',
  'price': 149,
  'compareAtPrice': 179,
  'stock': 48,
  'shipsToday': true,
  'specifications': [
    {'label': 'Chip', 'value': 'Apple H1'},
  ],
  'images': [
    {'url': 'https://res.cloudinary.com/x/image/upload/v1/a.png'},
  ],
  'ratingAverage': 4.6,
  'ratingCount': 412,
  ...changes,
};

/// Runs the tests for reading products from the REST API.
void main() {
  test('reads every field the app shows', () {
    final product = productFromApi(_json());
    expect(product.id, 'AUD-AIRPODS-3');
    expect((product.brand, product.category), ('Apple', 'Audio'));
    expect((product.listPriceCents, product.priceCents), (17900, 14900));
    expect(product.deal!.percentOff, 17);
    expect((product.stock, product.shipsToday), (48, true));
    expect((product.rating, product.reviewCount), (4.6, 412));
    expect(product.specs, {'Chip': 'Apple H1'});
    expect(
      product.image,
      'https://res.cloudinary.com/x/image/upload/'
      'c_limit,w_1000,q_auto,f_webp/v1/a.png',
    );
  });

  test('handles no discount, cents, no stock and missing details', () {
    final product = productFromApi({
      '_id': '1',
      'name': 'Stand',
      'sku': 'S',
      'price': 79.99,
      'compareAtPrice': null,
      'stock': 0,
    });
    expect((product.priceCents, product.deal), (7999, null));
    expect((product.isSoldOut, product.maxQuantity), (true, 0));
    expect((product.stockLabel, product.image), ('Sold out', ''));
  });

  test('loads every page', () async {
    final asked = <String?>[];
    final client = MockClient((request) async {
      final page = request.url.queryParameters['page'];
      asked.add(page);
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'data': [
              _json({'sku': 'P$page', 'name': 'Café $page'}),
            ],
            'pagination': {'hasNextPage': page == '1'},
          }),
        ),
        200,
      );
    });
    final products = await ApiProductRepository(ApiClient(client))
        .fetchProducts();
    expect(asked, ['1', '2']);
    expect(products.map((p) => p.name), ['Café 1', 'Café 2']);
  });

  test('throws when the server reports an error', () {
    final client = MockClient((_) async => http.Response('{}', 500));
    expect(
      ApiProductRepository(ApiClient(client)).fetchProducts(),
      throwsA(isA<ApiException>()),
    );
  });
}
