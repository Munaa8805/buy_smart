import '../models/account.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'api_client.dart';
import 'api_product_repository.dart';
import 'repositories.dart';

/// The shopper's cart, favorites and orders in the REST API.
class ApiShopRepository implements ShopRepository {
  const ApiShopRepository(this._api);

  /// Sends the requests.
  final ApiClient _api;

  /// Gets the cart with today's prices.
  @override
  Future<ServerCart> fetchCart() async =>
      _cart(await _api.send('GET', '/cart'));

  /// Adds, changes or removes a product in the cart.
  @override
  Future<ServerCart> setCartQuantity(
    Product product,
    int quantity, {
    required int before,
  }) async {
    final item = '/cart/items/${product.serverId}';
    if (quantity <= 0) return _cart(await _api.send('DELETE', item));
    if (before > 0) {
      try {
        return _cart(
          await _api.send('PATCH', item, body: {'quantity': quantity}),
        );
      } on ApiException catch (error) {
        // Removed on another device, so it has to be added again.
        if (error.status != 404) rethrow;
      }
    }
    return _cart(
      await _api.send(
        'POST',
        '/cart/items',
        body: {'productId': product.serverId, 'quantity': quantity},
      ),
    );
  }

  /// Gets the ids of all favorites.
  @override
  Future<List<String>> fetchFavorites() async => [
    for (final product in await _api.getAll('/favorites'))
      product['sku'] as String,
  ];

  /// Adds or removes a favorite.
  @override
  Future<void> setFavorite(Product product, {required bool saved}) =>
      _api.send(saved ? 'PUT' : 'DELETE', '/favorites/${product.serverId}');

  /// Gets every order.
  @override
  Future<List<Order>> fetchOrders() async =>
      [for (final order in await _api.getAll('/orders')) orderFromApi(order)]
        ..sort((a, b) => b.placedAt.compareTo(a.placedAt));

  /// Orders what is in the server's cart.
  @override
  Future<Order> placeOrder(Address address) async => _order(
    await _api.send(
      'POST',
      '/orders',
      body: {'shippingAddress': addressToApi(address)},
    ),
  );

  /// Cancels an order.
  @override
  Future<Order> cancelOrder(String id) async =>
      _order(await _api.send('POST', '/orders/$id/cancel'));

  /// Reads the cart in an answer.
  static ServerCart _cart(Map<String, dynamic> answer) {
    final data = answer['data'] as Map<String, dynamic>;
    return ServerCart(
      quantities: {
        for (final item in data['items'] as List)
          (item['product'] as Map)['sku'] as String: item['quantity'] as int,
      },
      subtotalCents: centsFromApi(data['subtotal'] as num),
    );
  }

  /// Reads the order in an answer.
  static Order _order(Map<String, dynamic> answer) =>
      orderFromApi(answer['data'] as Map<String, dynamic>);
}

/// Turns one order from the API into an [Order].
Order orderFromApi(Map<String, dynamic> json) => Order(
  id: json['_id'] as String,
  status: switch (json['status']) {
    'pending' => OrderStatus.pending,
    'confirmed' => OrderStatus.confirmed,
    'shipped' => OrderStatus.inTransit,
    'delivered' => OrderStatus.delivered,
    'cancelled' => OrderStatus.cancelled,
    final other => throw FormatException('Unknown order status', other),
  },
  placedAt: DateTime.parse(json['createdAt'] as String).toLocal(),
  updatedAt: DateTime.parse(json['updatedAt'] as String).toLocal(),
  totalCents: centsFromApi(json['total'] as num),
  address: addressFromApi(json['shippingAddress'] as Map<String, dynamic>),
  lines: [
    for (final item in json['items'] as List)
      OrderLine(
        productId: item['sku'] as String,
        name: item['name'] as String,
        quantity: item['quantity'] as int,
        unitCents: centsFromApi(item['price'] as num),
        image: smallerImage(item['image'] as String? ?? ''),
      ),
  ],
);

/// Turns an [Address] into the API's form. The API has no state field, so the
/// state goes behind the city: `Austin, TX`.
Map<String, dynamic> addressToApi(Address address) => {
  'fullName': address.recipient,
  'phone': address.phone,
  'line1': address.street,
  if (address.apartment.isNotEmpty) 'line2': address.apartment,
  'city': address.state.isEmpty
      ? address.city
      : '${address.city}, ${address.state}',
  if (address.zip.isNotEmpty) 'postalCode': address.zip,
  'country': address.country,
};

/// Turns an address from the API into an [Address].
Address addressFromApi(Map<String, dynamic> json) {
  final city = json['city'] as String;
  final comma = city.lastIndexOf(', ');
  return Address(
    recipient: json['fullName'] as String,
    phone: json['phone'] as String? ?? '',
    street: json['line1'] as String,
    apartment: json['line2'] as String? ?? '',
    city: comma < 0 ? city : city.substring(0, comma),
    state: comma < 0 ? '' : city.substring(comma + 2),
    zip: json['postalCode'] as String? ?? '',
    country: json['country'] as String? ?? '',
  );
}
