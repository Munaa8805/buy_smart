import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';
import 'common.dart';
import 'shop_page.dart';

/// Shows [child] once the products are loaded. Until then it shows progress,
/// or a way to try again.
class CatalogGate extends StatelessWidget {
  const CatalogGate({super.key, required this.child, this.tab});

  /// The page that needs the products.
  final Widget child;

  /// The highlighted tab while waiting.
  final ShopTab? tab;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final status = context.select((ShopModel shop) => shop.catalogStatus);
    return switch (status) {
      CatalogStatus.ready => child,
      CatalogStatus.loading => ShopPage(
        tab: tab,
        header: const BrandHeader(),
        slivers: const [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.orange,
                semanticsLabel: 'Loading products',
              ),
            ),
          ),
        ],
      ),
      CatalogStatus.failed => ShopPage.column(
        tab: tab,
        header: const BrandHeader(),
        children: [
          EmptyState(
            icon: Symbols.cloud_off,
            title: 'Couldn’t Load Products',
            message: 'Check your internet connection and try again.',
            action: PillButton(
              label: 'Try Again',
              onPressed: context.read<ShopModel>().loadCatalog,
            ),
          ),
        ],
      ),
    };
  }
}
