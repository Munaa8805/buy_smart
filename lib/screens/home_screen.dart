import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../models/product.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';
import '../widgets/shop_page.dart';

/// Icons for the categories known today. New ones get a general icon.
const _categoryIcons = {
  'Accessories': Symbols.keyboard,
  'Audio': Symbols.headphones,
  'Laptops': Symbols.laptop_mac,
  'Phones': Symbols.smartphone,
  'Smart Home': Symbols.home_iot_device,
  'Tablets': Symbols.tablet_mac,
  'Wearables': Symbols.watch,
};

/// The Home tab: search, deals, categories and highlights.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  /// Creates the state that holds this widget's changing data.
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// Holds the text in the search box.
class _HomeScreenState extends State<HomeScreen> {
  /// Text in the search box.
  final _search = TextEditingController();

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Opens Products, with a search or category if [query] has one.
  void _openProducts([Map<String, String>? query]) =>
      context.go(Uri(path: '/products', queryParameters: query).toString());

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final shop = context.read<ShopModel>();
    final products = shop.products;
    final categories = shop.categories;
    final deals = shop.deals.take(5).toList();
    // Products for the "Featured Products" grid.
    final featured = shop.topRated.take(4).toList();
    // The newest products, for the "Special Products" row.
    final fresh = products
        .where((p) => !p.isSoldOut && !featured.contains(p))
        .take(6)
        .toList();
    const inset = EdgeInsets.symmetric(horizontal: Gap.lg);

    // Adds the page's side padding around a section.
    Widget box(Widget child, {EdgeInsets padding = inset}) => SliverPadding(
      padding: padding,
      sliver: SliverToBoxAdapter(child: child),
    );
    // Empty space between sections.
    Widget gap(double height) =>
        SliverToBoxAdapter(child: SizedBox(height: height));

    return ShopPage(
      tab: ShopTab.home,
      header: const BrandHeader(),
      slivers: [
        gap(Gap.lg),
        box(
          SearchField(
            controller: _search,
            hint: 'Search headphones, watches, gear...',
            onSubmitted: (value) {
              final query = value.trim();
              _openProducts(query.isEmpty ? null : {'q': query});
            },
          ),
        ),
        gap(Gap.xl),
        if (deals.isNotEmpty) ...[
          box(_DealCarousel(deals), padding: EdgeInsets.zero),
          gap(Gap.lg),
        ],
        box(
          SectionHeader(
            'Categories',
            action: TextLink('See all', onPressed: _openProducts),
          ),
        ),
        gap(Gap.sm),
        box(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: inset,
            child: Row(
              spacing: Gap.sm,
              children: [
                for (final category in categories)
                  FilterPill(
                    label: category,
                    icon: _categoryIcons[category] ?? Symbols.category,
                    selected: category == categories.first,
                    selectedColor: AppColors.white,
                    onPressed: () => _openProducts({'cat': category}),
                  ),
              ],
            ),
          ),
          padding: EdgeInsets.zero,
        ),
        gap(Gap.xl),
        box(
          SectionHeader(
            'Featured Products',
            action: TextLink(
              'View ${countLabel(products.length, 'item')}',
              onPressed: _openProducts,
            ),
          ),
        ),
        gap(Gap.sm),
        SliverPadding(padding: inset, sliver: ProductGrid(featured)),
        gap(Gap.xl),
        box(
          SectionHeader(
            'Special Products',
            badge: const SolidTag('NEW', white: true),
            action: TextLink('See all', onPressed: _openProducts),
          ),
        ),
        gap(Gap.sm),
        box(
          SizedBox(
            height: 176 + ProductCard.detailsHeight(context),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: inset,
              itemCount: fresh.length,
              separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
              itemBuilder: (_, index) => SizedBox(
                width: 176,
                child: ProductCard(fresh[index], isNew: true),
              ),
            ),
          ),
          padding: EdgeInsets.zero,
        ),
        gap(Gap.xl),
      ],
    );
  }
}

/// Swipeable deals with dots below.
class _DealCarousel extends StatefulWidget {
  const _DealCarousel(this.products);

  /// The products on sale.
  final List<Product> products;

  /// Creates the state that holds this widget's changing data.
  @override
  State<_DealCarousel> createState() => _DealCarouselState();
}

/// Remembers which deal is showing.
class _DealCarouselState extends State<_DealCarousel> {
  /// Moves the pages; the next deal is partly visible.
  final _controller = PageController(viewportFraction: 0.88);

  /// Index of the deal showing, used for the dots.
  int _page = 0;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // The phone's text-size setting, so larger text still fits.
    final scaler = MediaQuery.textScalerOf(context);
    return Column(
      children: [
        SizedBox(
          height: 66 + scaler.scale(16 + 52 + 20 + 16),
          child: Padding(
            padding: const EdgeInsets.only(left: Gap.lg),
            child: PageView.builder(
              controller: _controller,
              padEnds: false,
              clipBehavior: Clip.none,
              itemCount: widget.products.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (_, index) => Padding(
                padding: const EdgeInsets.only(right: Gap.md),
                child: _DealBanner(widget.products[index], primary: index == 0),
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.sm),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: Gap.xs,
            children: [
              for (var i = 0; i < widget.products.length; i++)
                AnimatedContainer(
                  duration: Motion.stateChange,
                  width: i == _page ? 20 : 6,
                  height: 6,
                  decoration: ShapeDecoration(
                    color: i == _page
                        ? AppColors.orange
                        : AppColors.outlineVariant,
                    shape: const StadiumBorder(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One deal in the carousel.
class _DealBanner extends StatelessWidget {
  const _DealBanner(this.product, {required this.primary});

  /// The product on sale.
  final Product product;

  /// Whether the button is orange instead of white.
  final bool primary;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final deal = product.deal!;
    // Opens the product's page.
    void open() => context.push('/product/${product.id}');

    return SurfaceCard(
      onTap: open,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SolidTag('${deal.percentOff}% OFF'),
                    const SizedBox(width: Gap.sm),
                    Expanded(
                      child: Text(
                        product.brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.labelSm.tint(AppColors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headlineMd,
                ),
                FittedBox(fit: BoxFit.scaleDown, child: PriceText(product)),
                SmallPill(
                  label: 'Shop Deal',
                  trailing: Symbols.arrow_forward,
                  style: primary ? SmallPillStyle.orange : SmallPillStyle.white,
                  onPressed: open,
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.md),
          ProductThumb(product.image, size: 96, radius: Radii.lg),
        ],
      ),
    );
  }
}
