import '../models/product.dart';
import 'api_client.dart';
import 'repositories.dart';

/// Loads the products from the REST API.
class ApiProductRepository implements ProductRepository {
  const ApiProductRepository(this._api);

  /// Sends the requests.
  final ApiClient _api;

  /// Downloads every page of products, newest first.
  @override
  Future<List<Product>> fetchProducts() async => [
    for (final json in await _api.getAll('/products', signedIn: false))
      productFromApi(json),
  ];
}

/// Turns one product from the API into a [Product].
Product productFromApi(Map<String, dynamic> json) {
  final price = centsFromApi(json['price'] as num);
  final before = centsFromApi(json['compareAtPrice'] as num? ?? 0);
  return Product(
    // The SKU stays the same when the database is filled again; `_id` doesn't.
    id: json['sku'] as String,
    serverId: json['_id'] as String,
    name: json['name'] as String,
    brand: json['brand'] as String? ?? '',
    category: json['category'] as String? ?? 'Other',
    listPriceCents: before > price ? before : price,
    deal: before > price
        ? Deal(
            priceCents: price,
            percentOff: ((before - price) * 100 / before).round(),
          )
        : null,
    stock: (json['stock'] as num? ?? 0).toInt(),
    shipsToday: json['shipsToday'] as bool? ?? false,
    rating: (json['ratingAverage'] as num? ?? 0).toDouble(),
    reviewCount: (json['ratingCount'] as num? ?? 0).toInt(),
    overview: json['description'] as String? ?? '',
    specs: {
      for (final spec in json['specifications'] as List? ?? const [])
        '${spec['label']}': '${spec['value']}',
    },
    images: [
      for (final image in json['images'] as List? ?? const [])
        smallerImage(image['url'] as String),
    ],
  );
}

/// Dollars to cents: `79.99` becomes `7999`.
int centsFromApi(num dollars) => (dollars * 100).round();

/// Asks Cloudinary for a compressed copy. The originals can be over 1 MB.
String smallerImage(String url) => url.replaceFirst(
  '/image/upload/',
  '/image/upload/c_limit,w_1000,q_auto,f_webp/',
);
