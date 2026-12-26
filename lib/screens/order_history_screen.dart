import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../models/order.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/shop_page.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopModel>();
    final orders = shop.orders;
    final visible = [
      for (final order in orders)
        if (_filter == null || order.status == _filter) order,
    ];

    return ShopPage(
      tab: ShopTab.profile,
      header: TitleHeader(
        title: 'Order History',
        fallback: '/profile',
        trailing: InfoChip(countLabel(orders.length, 'order')),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(Gap.lg),
            child: Row(
              spacing: Gap.sm,
              children: [
                for (final status in [null, ...OrderStatus.values])
                  FilterPill(
                    label: status == null
                        ? 'All (${orders.length})'
                        : '${status.label} (${shop.countOrders(status)})',
                    selected: status == _filter,
                    onPressed: () => setState(() => _filter = status),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.lg),
          sliver: visible.isEmpty
              ? SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Symbols.receipt_long,
                    title: 'No Orders Here',
                    message: 'Orders you place will show up on this page.',
                    action: PillButton(
                      label: 'Browse Products',
                      onPressed: () => context.go('/products'),
                    ),
                  ),
                )
              : SliverList.separated(
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
                  itemBuilder: (_, index) => _OrderCard(visible[index]),
                ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final Order order;

  void _buyAgain(BuildContext context) {
    final added = context.read<ShopModel>().buyAgain(order);
    if (added < order.itemCount) {
      showMessage(context, 'Some items are at their order limit');
    }
    context.push('/cart');
  }

  @override
  Widget build(BuildContext context) {
    final inTransit = order.status == OrderStatus.inTransit;
    final muted = AppColors.onSurfaceVariant;
    final date = inTransit
        ? 'Placed ${formatDate(order.placedAt)}'
        : 'Delivered ${formatDate(order.deliveryDate)}';

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ORDER #${order.id}', style: AppText.monoSm),
                    Text(
                      '$date · ${countLabel(order.itemCount, 'item')}',
                      style: AppText.bodySm.tint(muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.sm),
              InfoChip.status(order.status),
            ],
          ),
          const HairLine(),
          for (final line in order.lines) ...[
            OrderLineTile(
              line,
              onTap: () => context.push('/product/${line.productId}'),
            ),
            const HairLine(),
          ],
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inTransit
                          ? 'Total (incl. delivery & tax)'
                          : 'Order Total',
                      style: AppText.bodySm.tint(muted),
                    ),
                    Text(
                      formatMoney(order.totalCents),
                      style: AppText.monoLg.copyWith(
                        fontSize: 18,
                        color: inTransit ? AppColors.orange : AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.sm),
              if (inTransit)
                SmallPill(
                  label: 'Track Order',
                  style: SmallPillStyle.tonal,
                  onPressed: () => context.push('/track/${order.id}'),
                )
              else
                SmallPill(
                  label: 'Buy Again',
                  style: SmallPillStyle.white,
                  onPressed: () => _buyAgain(context),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
