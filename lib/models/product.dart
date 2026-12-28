/// A limited-time price shown in the home carousel and charged at checkout.
class Deal {
  const Deal({required this.priceCents, required this.percentOff});

  /// The sale price, which is what the customer pays.
  final int priceCents;

  /// The number on the discount tag.
  final int percentOff;
}

/// One item in the store.
class Product {
  const Product({
    required this.id,
    required this.serverId,
    required this.name,
    required this.brand,
    required this.category,
    required this.listPriceCents,
    required this.stock,
    required this.rating,
    required this.reviewCount,
    required this.overview,
    required this.specs,
    required this.images,
    this.shipsToday = false,
    this.deal,
  });

  /// Unique code (the SKU), such as `AUD-PULSE-ANC`.
  final String id;

  /// The server's own id, used in requests about this product.
  final String serverId;

  /// The title shown on screen.
  final String name;

  /// Who makes it.
  final String brand;

  /// The group it belongs to, such as `Audio`.
  final String category;

  /// The normal price, in cents.
  final int listPriceCents;

  /// Units available.
  final int stock;

  /// Whether an order placed today is sent today.
  final bool shipsToday;

  /// Average score out of 5; only meaningful when there are reviews.
  final double rating;

  /// Number of reviews.
  final int reviewCount;

  /// The description on the details page.
  final String overview;

  /// Details table, such as `Weight` to `254 g`.
  final Map<String, String> specs;

  /// The current deal, or null.
  final Deal? deal;

  /// Web addresses of the photos, main photo first.
  final List<String> images;

  /// What the customer pays today.
  int get priceCents => deal?.priceCents ?? listPriceCents;

  /// The main photo; empty when there is none.
  String get image => images.firstOrNull ?? '';

  /// Whether none are left.
  bool get isSoldOut => stock <= 0;

  /// True when fewer than 5 are left.
  bool get isLowStock => stock < 5;

  /// `Sold out`, `4 left` or `18 in stock`.
  String get stockLabel => isSoldOut
      ? 'Sold out'
      : isLowStock
      ? '$stock left'
      : '$stock in stock';

  /// Most units one order may contain.
  int get maxQuantity => stock.clamp(0, 10);
}
