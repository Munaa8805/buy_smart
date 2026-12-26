import 'account.dart';

enum OrderStatus {
  inTransit('In Transit'),
  delivered('Delivered');

  const OrderStatus(this.label);
  final String label;
}

/// A purchased line. Name and price are copied so later catalog changes
/// never rewrite history.
class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.variant,
    required this.quantity,
    required this.unitCents,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    productId: json['productId'] as String,
    name: json['name'] as String,
    variant: json['variant'] as String,
    quantity: json['quantity'] as int,
    unitCents: json['unitCents'] as int,
  );

  final String productId;
  final String name;
  final String variant;
  final int quantity;
  final int unitCents;

  int get totalCents => unitCents * quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'variant': variant,
    'quantity': quantity,
    'unitCents': unitCents,
  };
}

/// A completed shipment step. Position in [Order.events] is the stage.
class ShipmentEvent {
  const ShipmentEvent({
    required this.title,
    required this.detail,
    required this.at,
  });

  factory ShipmentEvent.fromJson(Map<String, dynamic> json) => ShipmentEvent(
    title: json['title'] as String,
    detail: json['detail'] as String,
    at: DateTime.parse(json['at'] as String),
  );

  final String title;
  final String detail;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'title': title,
    'detail': detail,
    'at': at.toIso8601String(),
  };
}

class Order {
  const Order({
    required this.id,
    required this.status,
    required this.placedAt,
    required this.deliveryDate,
    required this.lines,
    required this.totalCents,
    required this.paidWith,
    required this.address,
    required this.trackingNumber,
    this.events = const [],
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    status: OrderStatus.values.byName(json['status'] as String),
    placedAt: DateTime.parse(json['placedAt'] as String),
    deliveryDate: DateTime.parse(json['deliveryDate'] as String),
    lines: [
      for (final line in json['lines'] as List)
        OrderLine.fromJson(line as Map<String, dynamic>),
    ],
    totalCents: json['totalCents'] as int,
    paidWith: json['paidWith'] as String,
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    trackingNumber: json['trackingNumber'] as String,
    events: [
      for (final event in json['events'] as List)
        ShipmentEvent.fromJson(event as Map<String, dynamic>),
    ],
  );

  final String id;
  final OrderStatus status;
  final DateTime placedAt;

  /// Expected date while in transit, actual date once delivered.
  final DateTime deliveryDate;
  final List<OrderLine> lines;
  final int totalCents;
  final String paidWith;
  final Address address;
  final String trackingNumber;

  /// Oldest first.
  final List<ShipmentEvent> events;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  Map<String, dynamic> toJson() => {
    'id': id,
    'status': status.name,
    'placedAt': placedAt.toIso8601String(),
    'deliveryDate': deliveryDate.toIso8601String(),
    'lines': [for (final line in lines) line.toJson()],
    'totalCents': totalCents,
    'paidWith': paidWith,
    'address': address.toJson(),
    'trackingNumber': trackingNumber,
    'events': [for (final event in events) event.toJson()],
  };
}
