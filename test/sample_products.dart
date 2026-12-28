import 'package:buy_smart/data/repositories.dart';
import 'package:buy_smart/models/product.dart';

/// The products used by the tests, so they never need the internet.
const sampleProducts = [
  Product(
    id: 'AUD-PULSE-ANC',
    serverId: 'id-AUD-PULSE-ANC',
    brand: 'BuySmart',
    images: [
      'assets/images/headphones.jpg',
      'assets/images/earbuds.jpg',
      'assets/images/speaker.jpg',
      'assets/images/charger.jpg',
    ],
    name: 'Pulse ANC Headphones',
    category: 'Audio',
    listPriceCents: 24900,
    deal: Deal(priceCents: 19900, percentOff: 20),
    stock: 18,
    rating: 4.9,
    reviewCount: 142,
    overview:
        'Engineered with hybrid active noise cancellation, 40mm custom '
        'neodymium drivers, and memory-foam ear cushions for all-day studio '
        'clarity. Seamlessly switches between laptop and phone via multipoint '
        'Bluetooth 5.3.',
    specs: {
      'Battery Life': '38 hrs (ANC On)',
      'Connectivity': 'BT 5.3 / USB-C',
      'Weight': '254 g',
      'Warranty': '2-Year BuySmart',
    },
  ),
  Product(
    id: 'WEA-PULSE-WATCH',
    serverId: 'id-WEA-PULSE-WATCH',
    brand: 'BuySmart',
    images: ['assets/images/smartwatch.jpg'],
    name: 'Apex Titanium Watch',
    category: 'Wearables',
    listPriceCents: 32900,
    stock: 9,
    rating: 4.8,
    reviewCount: 96,
    overview:
        'A titanium case, sapphire glass, and dual-band GPS for training and '
        'travel. Tracks heart rate, sleep, and routes, with an always-on '
        'display that stays readable in sunlight.',
    specs: {
      'Battery Life': '60 hrs',
      'Case': '45 mm titanium',
      'Water Rating': '10 ATM',
      'Warranty': '2-Year BuySmart',
    },
  ),
  Product(
    id: 'HOM-PULSE-SPK',
    serverId: 'id-HOM-PULSE-SPK',
    brand: 'BuySmart',
    images: ['assets/images/speaker.jpg'],
    name: 'Sonic Mini Speaker',
    category: 'Audio',
    listPriceCents: 9900,
    deal: Deal(priceCents: 8400, percentOff: 15),
    stock: 12,
    rating: 4.7,
    reviewCount: 88,
    overview:
        'Room-filling 360-degree sound in a compact fabric-wrapped body. Pair '
        'two for stereo, or take one outside for a full day on a single charge.',
    specs: {
      'Battery Life': '16 hrs',
      'Connectivity': 'BT 5.3 / Wi-Fi',
      'Weight': '620 g',
      'Warranty': '1-Year BuySmart',
    },
  ),
  Product(
    id: 'ACC-MECH-KEYS',
    serverId: 'id-ACC-MECH-KEYS',
    brand: 'BuySmart',
    images: ['assets/images/keyboard.jpg'],
    name: 'KeyCraft 65 Wireless',
    category: 'Workspace',
    listPriceCents: 15900,
    deal: Deal(priceCents: 11900, percentOff: 25),
    stock: 4,
    rating: 4.9,
    reviewCount: 117,
    overview:
        'A 65% mechanical keyboard with hot-swappable switches and a '
        'gasket-mounted plate for a soft, quiet keystroke. Connects to three '
        'devices and switches between them with one key.',
    specs: {
      'Battery Life': '200 hrs',
      'Connectivity': 'BT 5.1 / USB-C',
      'Weight': '780 g',
      'Warranty': '2-Year BuySmart',
    },
  ),
  Product(
    id: 'AUD-PULSE-MINI',
    serverId: 'id-AUD-PULSE-MINI',
    brand: 'BuySmart',
    images: ['assets/images/earbuds.jpg'],
    name: 'AeroBuds Pro 2',
    category: 'Audio',
    listPriceCents: 14900,
    stock: 24,
    rating: 4.7,
    reviewCount: 203,
    overview:
        'Lightweight earbuds with adaptive noise cancellation and a clear '
        'transparency mode. Three tip sizes and a pocketable charging case are '
        'included.',
    specs: {
      'Battery Life': '30 hrs with case',
      'Connectivity': 'BT 5.3',
      'Weight': '5.2 g each',
      'Warranty': '1-Year BuySmart',
    },
  ),
  Product(
    id: 'HOM-HALO-LAMP',
    serverId: 'id-HOM-HALO-LAMP',
    brand: 'BuySmart',
    images: ['assets/images/lamp.jpg'],
    name: 'Halo Desk Lamp',
    category: 'Workspace',
    listPriceCents: 8900,
    stock: 15,
    rating: 4.6,
    reviewCount: 64,
    overview:
        'An articulated LED lamp with even, flicker-free light. Adjust '
        'brightness and warmth by touch; it remembers your last setting.',
    specs: {
      'Brightness': '800 lm',
      'Color Range': '2700-6500 K',
      'Power': '10 W',
      'Warranty': '2-Year BuySmart',
    },
  ),
  Product(
    id: 'ACC-LAP-PACK',
    serverId: 'id-ACC-LAP-PACK',
    brand: 'BuySmart',
    images: ['assets/images/backpack.jpg'],
    name: 'Nomad Tech Pack',
    category: 'Carry',
    listPriceCents: 13500,
    stock: 7,
    rating: 4.8,
    reviewCount: 79,
    overview:
        'A weather-resistant pack with a suspended 16-inch laptop sleeve and '
        'an organizer panel for chargers and cables. Opens flat for security '
        'checks.',
    specs: {
      'Capacity': '22 L',
      'Laptop Fit': 'Up to 16 in',
      'Weight': '1.1 kg',
      'Warranty': '5-Year BuySmart',
    },
  ),
  Product(
    id: 'ACC-STEEL-BTL',
    serverId: 'id-ACC-STEEL-BTL',
    brand: 'BuySmart',
    images: ['assets/images/bottle.jpg'],
    name: 'HydroFlask Matte 24oz',
    category: 'Carry',
    listPriceCents: 4200,
    stock: 31,
    rating: 4.5,
    reviewCount: 151,
    overview:
        'Double-wall vacuum insulation in a powder-coated steel body that '
        'resists dents and slips. Fits most bag pockets and cup holders.',
    specs: {
      'Capacity': '24 oz',
      'Cold / Hot': '24 hrs / 12 hrs',
      'Weight': '380 g',
      'Warranty': '5-Year BuySmart',
    },
  ),
  Product(
    id: 'ACC-ERGO-MOUSE',
    serverId: 'id-ACC-ERGO-MOUSE',
    brand: 'BuySmart',
    images: ['assets/images/mouse.jpg'],
    name: 'Glide Pro Mouse',
    category: 'Workspace',
    listPriceCents: 7900,
    stock: 3,
    rating: 4.8,
    reviewCount: 105,
    overview:
        'A sculpted wireless mouse with quiet clicks and a precise sensor that '
        'tracks on glass. The metal wheel shifts between ratcheted and free '
        'scrolling.',
    specs: {
      'Battery Life': '70 days',
      'Connectivity': 'BT 5.1 / USB-C',
      'Sensor': '8,000 DPI',
      'Warranty': '2-Year BuySmart',
    },
  ),
  Product(
    id: 'ACC-TRIO-STAND',
    serverId: 'id-ACC-TRIO-STAND',
    brand: 'BuySmart',
    images: ['assets/images/charger.jpg'],
    name: 'Volt 3-in-1 Dock',
    category: 'Power',
    listPriceCents: 11900,
    stock: 19,
    rating: 4.9,
    reviewCount: 68,
    overview:
        'Charge a phone, watch, and earbuds from one aluminum stand. Magnetic '
        'alignment keeps your phone in place and readable while it charges.',
    specs: {
      'Phone Output': '15 W',
      'Input': 'USB-C PD 30 W',
      'Weight': '410 g',
      'Warranty': '2-Year BuySmart',
    },
  ),
];

/// Returns [products], or fails while [products] is null.
class FakeProductRepository implements ProductRepository {
  FakeProductRepository([this.products = sampleProducts]);

  /// The products to return.
  List<Product>? products;

  /// Returns the products or throws, like a missing connection.
  @override
  Future<List<Product>> fetchProducts() async =>
      products ?? (throw Exception('offline'));
}
