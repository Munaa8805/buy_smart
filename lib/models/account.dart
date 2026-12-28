import 'order.dart';

/// The person who is signed in.
class AppUser {
  const AppUser({
    required this.name,
    required this.username,
    required this.email,
    this.phone = '',
    this.address,
    this.isPro = false,
  });

  /// Creates the object from saved data.
  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    name: json['name'] as String,
    username: json['username'] as String,
    email: json['email'] as String,
    // Missing from users saved before these fields existed.
    phone: json['phone'] as String? ?? '',
    address: switch (json['address']) {
      final Map<String, dynamic> address => Address.fromJson(address),
      _ => null,
    },
    isPro: json['isPro'] as bool? ?? false,
  );

  /// Full name shown in Profile.
  final String name;

  /// Short name shown after `@`.
  final String username;

  /// Email address; also identifies the account.
  final String email;

  /// Phone number; empty when there is none.
  final String phone;

  /// The address saved on the server, or null. [AccountData.address] is the
  /// one to show, because it also has the recipient.
  final Address? address;

  /// Whether this is a Pro member.
  final bool isPro;

  /// A copy with another phone number or address.
  AppUser copyWith({String? phone, Address? address}) => AppUser(
    name: name,
    username: username,
    email: email,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    isPro: isPro,
  );

  /// Turns this object into data that can be saved.
  Map<String, dynamic> toJson() => {
    'name': name,
    'username': username,
    'email': email,
    'phone': phone,
    'address': address?.toJson(),
    'isPro': isPro,
  };
}

/// Where orders are delivered.
class Address {
  const Address({
    required this.recipient,
    required this.street,
    required this.city,
    this.label = 'Home',
    this.apartment = '',
    this.state = '',
    this.zip = '',
    this.country = '',
    this.phone = '',
  });

  /// Creates the object from saved data.
  factory Address.fromJson(Map<String, dynamic> json) {
    var city = json['city'] as String;
    var state = json['state'] as String?;
    var zip = json['zip'] as String?;
    // Older addresses keep the city, state and ZIP together in `city`.
    if (state == null) {
      final parts = _oldCityLine.firstMatch(city);
      if (parts != null) {
        city = parts[1]!;
        state = parts[2];
        zip = parts[3];
      }
    }
    return Address(
      recipient: json['recipient'] as String,
      label: json['label'] as String? ?? 'Home',
      street: json['street'] as String,
      apartment: json['apartment'] as String? ?? '',
      city: city,
      state: state ?? '',
      zip: zip ?? '',
      // Missing from addresses saved before these fields existed.
      country: json['country'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }

  /// Splits `San Francisco, CA 94110` into city, state and ZIP.
  static final _oldCityLine = RegExp(
    r'^(.+?),\s*(.+?)\s+(\S*\d\S*(?: \S*\d\S*)?)$',
  );

  /// Who receives the parcel.
  final String recipient;

  /// Name for the address, such as `Home` or `Office`.
  final String label;

  /// Street and house number.
  final String street;

  /// Apartment, suite or unit; empty when there is none.
  final String apartment;

  /// City or town.
  final String city;

  /// State or province.
  final String state;

  /// ZIP or postal code.
  final String zip;

  /// Two-letter country code, such as `US`.
  final String country;

  /// Phone number for the delivery.
  final String phone;

  /// Whether [other] is the same place, whoever receives the parcel.
  bool isSamePlace(Address other) =>
      singleLine == other.singleLine && country == other.country;

  /// Whether it has everything an order needs.
  bool get isComplete => country.isNotEmpty && phone.isNotEmpty;

  /// Street plus apartment, if there is one.
  String get streetLine => apartment.isEmpty ? street : '$street, $apartment';

  /// City, state and ZIP, such as `San Francisco, CA 94110`.
  String get cityLine {
    final region = '$state $zip'.trim();
    return region.isEmpty ? city : '$city, $region';
  }

  /// The whole address on one line.
  String get singleLine => '$streetLine, $cityLine';

  /// Turns this object into data that can be saved.
  Map<String, dynamic> toJson() => {
    'recipient': recipient,
    'label': label,
    'street': street,
    'apartment': apartment,
    'city': city,
    'state': state,
    'zip': zip,
    'country': country,
    'phone': phone,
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

  /// Creates the object from saved data.
  factory PaymentCard.fromJson(Map<String, dynamic> json) => PaymentCard(
    holder: json['holder'] as String,
    last4: json['last4'] as String,
    expiry: json['expiry'] as String,
    brand: json['brand'] as String,
  );

  /// Name on the card.
  final String holder;

  /// Last four digits of the card number.
  final String last4;

  /// Expiry date as `MM/YY`.
  final String expiry;

  /// Card type, such as `Visa`.
  final String brand;

  /// Text shown on screen, such as `Visa •••• 4829`.
  String get label => '$brand •••• $last4';

  /// Turns this object into data that can be saved.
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
    Map<String, String>? paidWith,
    this.address,
    this.alertsEnabled = true,
  }) : cart = cart ?? {},
       favorites = favorites ?? [],
       orders = orders ?? [],
       cards = cards ?? [],
       paidWith = paidWith ?? {};

  /// Creates the object from saved data.
  factory AccountData.fromJson(Map<String, dynamic> json) {
    // Reads a list of saved objects.
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) => [
      for (final item in json[key] as List) parse(item as Map<String, dynamic>),
    ];
    final address = json['address'] as Map<String, dynamic>?;
    return AccountData(
      cart: Map<String, int>.from(json['cart'] as Map),
      favorites: List<String>.from(json['favorites'] as List),
      orders: list('orders', Order.fromJson),
      cards: list('cards', PaymentCard.fromJson),
      paidWith: Map<String, String>.from(json['paidWith'] as Map? ?? const {}),
      address: address == null ? null : Address.fromJson(address),
      alertsEnabled: json['alertsEnabled'] as bool,
    );
  }

  /// Product id to quantity, in the order items were added.
  final Map<String, int> cart;

  /// Ids of the favorite products.
  final List<String> favorites;

  /// Newest first.
  final List<Order> orders;

  /// The first card is the default.
  final List<PaymentCard> cards;

  /// Order id to the label of the card used. The server doesn't keep it.
  final Map<String, String> paidWith;

  /// Shipping address, or null when none is saved.
  Address? address;

  /// Whether the alerts switch in Profile is on.
  bool alertsEnabled;

  /// Turns this object into data that can be saved.
  Map<String, dynamic> toJson() => {
    'cart': cart,
    'favorites': favorites,
    'orders': [for (final order in orders) order.toJson()],
    'cards': [for (final card in cards) card.toJson()],
    'paidWith': paidWith,
    'address': address?.toJson(),
    'alertsEnabled': alertsEnabled,
  };
}
