import 'account.dart';

/// Where an order is in its delivery.
enum OrderStatus {
  /// Received by the store.
  pending('Order Placed'),

  /// Accepted and being packed.
  confirmed('Confirmed'),

  /// On its way.
  inTransit('In Transit'),

  /// Arrived.
  delivered('Delivered'),

  /// Stopped before it was shipped.
  cancelled('Cancelled');

  const OrderStatus(this.label);

  /// The text shown on screen.
  final String label;
}

/// A purchased line. Name and price are copied so later catalog changes
/// never rewrite history.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unitCents,
    required this.image,
  });

  /// Creates the object from saved data.
  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    productId: json['productId'] as String,
    name: json['name'] as String,
    quantity: json['quantity'] as int,
    unitCents: json['unitCents'] as int,
    // Older orders used the product id as the name of a built-in photo.
    image: json['image'] as String? ?? 'assets/images/${json['productId']}.jpg',
  );

  /// Id of the product that was bought.
  final String productId;

  /// Product name at the time of purchase.
  final String name;

  /// Units bought.
  final int quantity;

  /// Price of one unit, in cents.
  final int unitCents;

  /// Photo at the time of purchase.
  final String image;

  /// Price of all units, in cents.
  int get totalCents => unitCents * quantity;

  /// Turns this object into data that can be saved.
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'quantity': quantity,
    'unitCents': unitCents,
    'image': image,
  };
}

/// A completed purchase.
class Order {
  const Order({
    required this.id,
    required this.status,
    required this.placedAt,
    required this.updatedAt,
    required this.lines,
    required this.totalCents,
    required this.address,
  });

  /// Creates the object from saved data.
  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    status: OrderStatus.values.byName(json['status'] as String),
    placedAt: DateTime.parse(json['placedAt'] as String),
    // Orders saved by older versions have no update time.
    updatedAt: DateTime.parse(
      (json['updatedAt'] ?? json['placedAt']) as String,
    ),
    lines: [
      for (final line in json['lines'] as List)
        OrderLine.fromJson(line as Map<String, dynamic>),
    ],
    totalCents: json['totalCents'] as int,
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
  );

  /// The server's id for the order.
  final String id;

  /// How far along it is.
  final OrderStatus status;

  /// When it was ordered.
  final DateTime placedAt;

  /// When the status last changed.
  final DateTime updatedAt;

  /// The products bought.
  final List<OrderLine> lines;

  /// Price of the products in cents, without delivery and tax.
  final int totalCents;

  /// Where it was sent.
  final Address address;

  /// Short order number: the last 8 characters of a long [id].
  String get number =>
      id.length <= 12 ? id : id.substring(id.length - 8).toUpperCase();

  /// Whether it can still be cancelled.
  bool get canCancel =>
      status == OrderStatus.pending || status == OrderStatus.confirmed;

  /// Whether it is still being packed or delivered.
  bool get isActive => canCancel || status == OrderStatus.inTransit;

  /// Total units in the order.
  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  /// Turns this object into data that can be saved.
  Map<String, dynamic> toJson() => {
    'id': id,
    'status': status.name,
    'placedAt': placedAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'lines': [for (final line in lines) line.toJson()],
    'totalCents': totalCents,
    'address': address.toJson(),
  };
}
