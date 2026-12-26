import 'package:flutter/material.dart';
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

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.category, this.query});

  /// Initial filters, taken from the link that opened the page.
  final String? category;
  final String? query;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final _search = TextEditingController(text: widget.query);
  late ProductCategory? _category = ProductCategory.fromLabel(widget.category);

  @override
  void didUpdateWidget(ProductsScreen old) {
    super.didUpdateWidget(old);
    if (old.category != widget.category || old.query != widget.query) {
      _category = ProductCategory.fromLabel(widget.category);
      _search.text = widget.query ?? '';
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _category = null;
    _search.clear();
  });

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final visible = [
      for (final product in context.read<ShopModel>().products)
        if ((_category == null || product.category == _category) &&
            product.name.toLowerCase().contains(query))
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
                for (final category in [null, ...ProductCategory.values])
                  FilterPill(
                    label: category?.label ?? 'All',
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
