import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';
import '../widgets/shop_page.dart';

/// The Products tab: the catalog with search and category filters.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.category, this.query});

  /// Initial filters, taken from the link that opened the page.
  final String? category;

  /// Text to search for at the start.
  final String? query;

  /// Creates the state that holds this widget's changing data.
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

/// Holds the current filters.
class _ProductsScreenState extends State<ProductsScreen> {
  /// Text in the search box.
  late final _search = TextEditingController(text: widget.query);

  /// The chosen category; null shows all.
  late String? _category = widget.category;

  /// Updates the filters when a new link opens this page.
  @override
  void didUpdateWidget(ProductsScreen old) {
    super.didUpdateWidget(old);
    if (old.category != widget.category || old.query != widget.query) {
      _category = widget.category;
      _search.text = widget.query ?? '';
    }
  }

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Removes all filters.
  void _clear() => setState(() {
    _category = null;
    _search.clear();
  });

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final shop = context.read<ShopModel>();
    // Products that match both filters.
    final visible = [
      for (final product in shop.products)
        if ((_category == null || product.category == _category) &&
            '${product.brand} ${product.name}'.toLowerCase().contains(query))
          product,
    ];

    return ShopPage(
      tab: ShopTab.products,
      header: const BrandHeader(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.lg, Gap.lg),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text('All Products', style: AppText.headlineLg),
                      ),
                    ),
                    Text(
                      countLabel(visible.length, 'item'),
                      style: AppText.monoSm.tint(AppColors.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                SearchField(
                  controller: _search,
                  hint: 'Filter by product name...',
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => setState(() {}),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gap.lg),
            child: Row(
              spacing: Gap.sm,
              children: [
                for (final category in [null, ...shop.categories])
                  FilterPill(
                    label: category ?? 'All',
                    selected: category == _category,
                    onPressed: () => setState(() => _category = category),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, 20, Gap.lg, Gap.xl),
          sliver: visible.isEmpty
              ? SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Symbols.search_off,
                    title: 'No Products Found',
                    message: 'Try a different name or category.',
                    action: PillButton(
                      label: 'Clear Filters',
                      onPressed: _clear,
                    ),
                  ),
                )
              : ProductGrid(visible),
        ),
      ],
    );
  }
}
