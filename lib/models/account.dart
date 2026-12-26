import 'order.dart';

class AppUser {
  const AppUser({
    required this.name,
    required this.username,
    required this.email,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    name: json['name'] as String,
    username: json['username'] as String,
    email: json['email'] as String,
  );

  final String name;
  final String username;
  final String email;

  Map<String, dynamic> toJson() => {
    'name': name,
    'username': username,
    'email': email,
  };
}

class Address {
  const Address({
    required this.recipient,
    required this.street,
    required this.city,
    this.apartment = '',
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    recipient: json['recipient'] as String,
    street: json['street'] as String,
    // Missing from addresses saved before this field existed.
    apartment: json['apartment'] as String? ?? '',
    city: json['city'] as String,
  );

  final String recipient;
  final String street;

  /// Apartment, suite or unit; empty when there is none.
  final String apartment;

  /// City, state and ZIP on one line.
  final String city;

  String get streetLine => apartment.isEmpty ? street : '$street, $apartment';
  String get singleLine => '$streetLine, $city';

  Map<String, dynamic> toJson() => {
    'recipient': recipient,
    'street': street,
    'apartment': apartment,
    'city': city,
  };
}

/// A saved card. The full number and CVV are never kept.
class PaymentCard {
  const PaymentCard({
    required this.holder,
    required this.last4,
    required this.expiry,
    this.brand = 'Visa',
  });

  factory PaymentCard.fromJson(Map<String, dynamic> json) => PaymentCard(
    holder: json['holder'] as String,
    last4: json['last4'] as String,
    expiry: json['expiry'] as String,
    brand: json['brand'] as String,
  );

  final String holder;
  final String last4;
  final String expiry;
  final String brand;

  String get label => '$brand •••• $last4';

  Map<String, dynamic> toJson() => {
    'holder': holder,
    'last4': last4,
    'expiry': expiry,
    'brand': brand,
  };
}

/// Everything saved for one shopper (or for the guest session).
class AccountData {
  AccountData({
    Map<String, int>? cart,
    List<String>? favorites,
    List<Order>? orders,
    List<PaymentCard>? cards,
    this.address,
    this.alertsEnabled = true,
  }) : cart = cart ?? {},
       favorites = favorites ?? [],
       orders = orders ?? [],
       cards = cards ?? [];

  factory AccountData.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) => [
      for (final item in json[key] as List) parse(item as Map<String, dynamic>),
    ];
    final address = json['address'] as Map<String, dynamic>?;
    return AccountData(
      cart: Map<String, int>.from(json['cart'] as Map),
      favorites: List<String>.from(json['favorites'] as List),
      orders: list('orders', Order.fromJson),
      cards: list('cards', PaymentCard.fromJson),
      address: address == null ? null : Address.fromJson(address),
      alertsEnabled: json['alertsEnabled'] as bool,
    );
  }

  /// Product id to quantity, in the order items were added.
  final Map<String, int> cart;
  final List<String> favorites;

  /// Newest first.
  final List<Order> orders;

  /// The first card is the default.
  final List<PaymentCard> cards;
  Address? address;
  bool alertsEnabled;

  Map<String, dynamic> toJson() => {
    'cart': cart,
    'favorites': favorites,
    'orders': [for (final order in orders) order.toJson()],
    'cards': [for (final card in cards) card.toJson()],
    'address': address?.toJson(),
    'alertsEnabled': alertsEnabled,
  };
}
