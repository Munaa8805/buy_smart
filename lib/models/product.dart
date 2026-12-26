enum ProductCategory {
  audio('Audio'),
  wearables('Wearables'),
  workspace('Workspace'),
  carry('Carry'),
  power('Power');

  const ProductCategory(this.label);
  final String label;

  static ProductCategory? fromLabel(String? label) {
    for (final category in values) {
      if (category.label == label) return category;
    }
    return null;
  }
}

/// A limited-time price shown in the home carousel and charged at checkout.
class Deal {
  const Deal({
    required this.priceCents,
    required this.percentOff,
    required this.campaign,
  });

  final int priceCents;
  final int percentOff;
  final String campaign;
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.listPriceCents,
    required this.stock,
    required this.rating,
    required this.reviewCount,
    required this.variant,
    required this.overview,
    required this.specs,
    this.deal,
    this.isNew = false,
    this.isFeatured = false,
    this.extraImages = const [],
  });

  final String id;
  final String name;
  final ProductCategory category;
  final int listPriceCents;
  final int stock;
  final double rating;
  final int reviewCount;
  final String variant;
  final String overview;
  final Map<String, String> specs;
  final Deal? deal;
  final bool isNew;
  final bool isFeatured;
  final List<String> extraImages;

  /// What the customer pays today.
  int get priceCents => deal?.priceCents ?? listPriceCents;

  String get image => 'assets/images/$id.jpg';
  List<String> get gallery => [image, ...extraImages];

  bool get isLowStock => stock < 5;
  String get stockLabel => isLowStock ? '$stock left' : '$stock in stock';

  /// Most units one order may contain.
  int get maxQuantity => stock < 10 ? stock : 10;
}
