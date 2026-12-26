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

const _categoryIcons = {
  ProductCategory.audio: Symbols.headphones,
  ProductCategory.wearables: Symbols.watch,
  ProductCategory.workspace: Symbols.keyboard,
  ProductCategory.carry: Symbols.backpack,
  ProductCategory.power: Symbols.battery_charging_full,
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openProducts([Map<String, String>? query]) =>
      context.go(Uri(path: '/products', queryParameters: query).toString());

  @override
  Widget build(BuildContext context) {
    final products = context.read<ShopModel>().products;
    final deals = [
      for (final campaign in const ['Winter Drop', 'Desk Setup', 'Flash Sale'])
        ...products.where((p) => p.deal?.campaign == campaign),
    ];
    final featured = products.where((p) => p.isFeatured).toList();
    final fresh = products.where((p) => p.isNew).toList();
    const inset = EdgeInsets.symmetric(horizontal: Gap.lg);

    Widget box(Widget child, {EdgeInsets padding = inset}) => SliverPadding(
      padding: padding,
      sliver: SliverToBoxAdapter(child: child),
    );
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
        box(_DealCarousel(deals), padding: EdgeInsets.zero),
        gap(Gap.lg),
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
                for (final category in ProductCategory.values)
                  FilterPill(
                    label: category.label,
                    icon: _categoryIcons[category],
                    selected: category == ProductCategory.audio,
                    selectedColor: AppColors.white,
                    onPressed: () => _openProducts({'cat': category.label}),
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
              itemBuilder: (_, index) =>
                  SizedBox(width: 176, child: ProductCard(fresh[index])),
            ),
          ),
          padding: EdgeInsets.zero,
        ),
        gap(Gap.xl),
      ],
    );
  }
}

class _DealCarousel extends StatefulWidget {
  const _DealCarousel(this.products);

  final List<Product> products;

  @override
  State<_DealCarousel> createState() => _DealCarouselState();
}

class _DealCarouselState extends State<_DealCarousel> {
  final _controller = PageController(viewportFraction: 0.88);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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

class _DealBanner extends StatelessWidget {
  const _DealBanner(this.product, {required this.primary});

  final Product product;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final deal = product.deal!;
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
                        deal.campaign,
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
