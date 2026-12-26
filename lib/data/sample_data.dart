import '../models/account.dart';
import '../models/order.dart';
import '../models/product.dart';

const demoUser = AppUser(
  name: 'Alex Mercer',
  username: 'alex_mercer',
  email: 'alex@buysmart.app',
);

const sampleProducts = [
  Product(
    id: 'headphones',
    name: 'Pulse ANC Headphones',
    category: ProductCategory.audio,
    listPriceCents: 24900,
    deal: Deal(priceCents: 19900, percentOff: 20, campaign: 'Winter Drop'),
    stock: 18,
    rating: 4.9,
    reviewCount: 142,
    variant: 'Matte Obsidian',
    isFeatured: true,
    extraImages: [
      'assets/images/earbuds.jpg',
      'assets/images/speaker.jpg',
      'assets/images/charger.jpg',
    ],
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
    id: 'smartwatch',
    name: 'Apex Titanium Watch',
    category: ProductCategory.wearables,
    listPriceCents: 32900,
    stock: 9,
    rating: 4.8,
    reviewCount: 96,
    variant: '45mm Obsidian Strap',
    isFeatured: true,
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
    id: 'speaker',
    name: 'Sonic Mini Speaker',
    category: ProductCategory.audio,
    listPriceCents: 9900,
    deal: Deal(priceCents: 8400, percentOff: 15, campaign: 'Flash Sale'),
    stock: 12,
    rating: 4.7,
    reviewCount: 88,
    variant: 'Graphite',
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
    id: 'keyboard',
    name: 'KeyCraft 65 Wireless',
    category: ProductCategory.workspace,
    listPriceCents: 15900,
    deal: Deal(priceCents: 11900, percentOff: 25, campaign: 'Desk Setup'),
    stock: 4,
    rating: 4.9,
    reviewCount: 117,
    variant: 'Tactile Brown',
    isFeatured: true,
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
    id: 'earbuds',
    name: 'AeroBuds Pro 2',
    category: ProductCategory.audio,
    listPriceCents: 14900,
    stock: 24,
    rating: 4.7,
    reviewCount: 203,
    variant: 'Titanium Gray',
    isFeatured: true,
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
    id: 'lamp',
    name: 'Halo Desk Lamp',
    category: ProductCategory.workspace,
    listPriceCents: 8900,
    stock: 15,
    rating: 4.6,
    reviewCount: 64,
    variant: 'Matte Black',
    isNew: true,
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
    id: 'backpack',
    name: 'Nomad Tech Pack',
    category: ProductCategory.carry,
    listPriceCents: 13500,
    stock: 7,
    rating: 4.8,
    reviewCount: 79,
    variant: 'Slate',
    isNew: true,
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
    id: 'bottle',
    name: 'HydroFlask Matte 24oz',
    category: ProductCategory.carry,
    listPriceCents: 4200,
    stock: 31,
    rating: 4.5,
    reviewCount: 151,
    variant: 'Onyx',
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
    id: 'mouse',
    name: 'Glide Pro Mouse',
    category: ProductCategory.workspace,
    listPriceCents: 7900,
    stock: 3,
    rating: 4.8,
    reviewCount: 105,
    variant: 'Matte Black',
    isNew: true,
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
    id: 'charger',
    name: 'Volt 3-in-1 Dock',
    category: ProductCategory.power,
    listPriceCents: 11900,
    stock: 19,
    rating: 4.9,
    reviewCount: 68,
    variant: '15W Aluminum',
    isNew: true,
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

/// Pre-filled account behind [demoUser], matching the designs.
AccountData demoAccount() {
  const address = Address(
    recipient: 'Alex Mercer',
    street: '742 Valencia St',
    apartment: 'Apt 4B',
    city: 'San Francisco, CA 94110',
  );
  const paidWith = 'Visa •••• 4829';

  return AccountData(
    cart: {'headphones': 1, 'earbuds': 1},
    favorites: ['headphones', 'smartwatch', 'keyboard'],
    address: address,
    cards: [
      const PaymentCard(holder: 'Alex Mercer', last4: '4829', expiry: '09/28'),
    ],
    orders: [
      Order(
        id: 'BS-84920',
        status: OrderStatus.inTransit,
        placedAt: DateTime(2026, 12, 25, 6, 5),
        deliveryDate: DateTime(2026, 12, 27),
        totalCents: 44184,
        paidWith: paidWith,
        address: address,
        trackingNumber: 'BSX-9941-2084',
        lines: const [
          OrderLine(
            productId: 'headphones',
            name: 'Pulse ANC Headphones',
            variant: 'Matte Obsidian',
            quantity: 1,
            unitCents: 24900,
          ),
          OrderLine(
            productId: 'earbuds',
            name: 'AeroBuds Pro 2',
            variant: 'Titanium Gray',
            quantity: 1,
            unitCents: 14900,
          ),
        ],
        events: [
          ShipmentEvent(
            title: 'Order Confirmed & Packed',
            detail: 'Payment verified · Visa •••• 4829',
            at: DateTime(2026, 12, 25, 6, 5),
          ),
          ShipmentEvent(
            title: 'Departed Fulfillment Center',
            detail: 'Oakland Distribution Center, CA',
            at: DateTime(2026, 12, 25, 9, 40),
          ),
          ShipmentEvent(
            title: 'Arrived at Regional Hub',
            detail: 'San Francisco Hub, CA',
            at: DateTime(2026, 12, 25, 14, 15),
          ),
        ],
      ),
      Order(
        id: 'BS-84105',
        status: OrderStatus.delivered,
        placedAt: DateTime(2026, 12, 8),
        deliveryDate: DateTime(2026, 12, 11),
        totalCents: 32900,
        paidWith: paidWith,
        address: address,
        trackingNumber: 'BSX-9817-5530',
        lines: const [
          OrderLine(
            productId: 'smartwatch',
            name: 'Apex Titanium Watch',
            variant: '45mm Obsidian Strap',
            quantity: 1,
            unitCents: 32900,
          ),
        ],
      ),
      Order(
        id: 'BS-83742',
        status: OrderStatus.delivered,
        placedAt: DateTime(2026, 11, 21),
        deliveryDate: DateTime(2026, 11, 24),
        totalCents: 25700,
        paidWith: paidWith,
        address: address,
        trackingNumber: 'BSX-9702-1146',
        lines: const [
          OrderLine(
            productId: 'keyboard',
            name: 'KeyCraft 65 Wireless',
            variant: 'Tactile Brown',
            quantity: 1,
            unitCents: 16900,
          ),
          OrderLine(
            productId: 'mouse',
            name: 'Glide Pro Mouse',
            variant: 'Matte Black',
            quantity: 1,
            unitCents: 8800,
          ),
        ],
      ),
      Order(
        id: 'BS-82914',
        status: OrderStatus.delivered,
        placedAt: DateTime(2026, 10, 15),
        deliveryDate: DateTime(2026, 10, 18),
        totalCents: 13800,
        paidWith: paidWith,
        address: address,
        trackingNumber: 'BSX-9588-7702',
        lines: const [
          OrderLine(
            productId: 'bottle',
            name: 'HydroFlask Matte 24oz',
            variant: 'Onyx',
            quantity: 2,
            unitCents: 4400,
          ),
          OrderLine(
            productId: 'charger',
            name: 'Volt 3-in-1 Dock',
            variant: '15W Aluminum',
            quantity: 1,
            unitCents: 5000,
          ),
        ],
      ),
    ],
  );
}
