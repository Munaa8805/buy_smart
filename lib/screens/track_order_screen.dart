import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../models/order.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/shop_page.dart';

class TrackOrderScreen extends StatelessWidget {
  const TrackOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final order = context.watch<ShopModel>().orderById(orderId);
    if (order == null) {
      return ShopPage.column(
        tab: ShopTab.profile,
        header: const TitleHeader(title: 'Track Order', fallback: '/orders'),
        children: [
          EmptyState(
            icon: Symbols.local_shipping,
            title: 'Order Not Found',
            message: 'There is no order #$orderId on this account.',
          ),
        ],
      );
    }

    final muted = AppColors.onSurfaceVariant;
    return ShopPage.column(
      tab: ShopTab.profile,
      header: TitleHeader(
        title: 'Track Order',
        fallback: '/orders',
        trailing: InfoChip('#${order.id}'),
      ),
      children: [
        _Summary(order),
        const SizedBox(height: Gap.lg),
        _Timeline(order),
        const SizedBox(height: Gap.lg),
        SurfaceCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(Radii.base),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
                child: const Icon(
                  Symbols.location_on,
                  size: 20,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delivery Address', style: AppText.titleMd),
                    const SizedBox(height: Gap.xs),
                    Text(
                      '${order.address.recipient} · ${order.address.singleLine}',
                      style: AppText.bodySm.tint(muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.lg),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Items in Shipment', style: AppText.titleLg),
                  ),
                  Text(
                    countLabel(order.itemCount, 'item'),
                    style: AppText.monoSm.tint(muted),
                  ),
                ],
              ),
              const HairLine(),
              for (final (index, line) in order.lines.indexed) ...[
                if (index > 0) const SizedBox(height: Gap.md),
                OrderLineTile(
                  line,
                  onTap: () => context.push('/product/${line.productId}'),
                ),
              ],
              const HairLine(),
              AmountRow(
                label: 'Total Paid (incl. delivery & tax)',
                amount: formatMoney(order.totalCents),
                labelStyle: AppText.bodySm.tint(muted),
                amountStyle: AppText.monoLg.copyWith(
                  fontSize: 18,
                  color: AppColors.orange,
                ),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatefulWidget {
  const _Summary(this.order);

  final Order order;

  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  static const _stages = 4;

  bool _copied = false;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.order.trackingNumber));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1800), () {
      setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final delivered = order.status == OrderStatus.delivered;
    final stage = delivered ? _stages : order.events.length;
    final muted = AppColors.onSurfaceVariant;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      delivered ? 'Delivered' : 'Estimated Delivery',
                      style: AppText.bodySm.tint(muted),
                    ),
                    const SizedBox(height: Gap.xs),
                    Text(
                      formatDate(order.deliveryDate),
                      style: AppText.headlineMd,
                    ),
                  ],
                ),
              ),
              InfoChip.status(order.status),
            ],
          ),
          const SizedBox(height: Gap.md),
          Semantics(
            label: 'Shipment stage $stage of $_stages',
            child: Row(
              spacing: Gap.xs,
              children: [
                for (var i = 0; i < _stages; i++)
                  Expanded(
                    child: Container(
                      height: 6,
                      decoration: ShapeDecoration(
                        color: i < stage
                            ? AppColors.orange
                            : AppColors.surfaceHighest,
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const HairLine(),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('BuySmart Express', style: AppText.bodySm.tint(muted)),
                    Text(order.trackingNumber, style: AppText.monoSm),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _copy,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.onSurface,
                  backgroundColor: AppColors.surfaceHigh,
                  side: const BorderSide(color: AppColors.outlineVariant),
                  shape: const StadiumBorder(),
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: Gap.md),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: AppText.labelSm,
                ),
                icon: Icon(
                  _copied ? Symbols.check : Symbols.content_copy,
                  size: 14,
                ),
                label: Text(_copied ? 'Copied' : 'Copy ID'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.order);

  final Order order;

  static const _icons = [
    Symbols.check_circle,
    Symbols.inventory_2,
    Symbols.local_shipping,
  ];

  @override
  Widget build(BuildContext context) {
    final events = order.events;
    final delivered = order.status == OrderStatus.delivered;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Shipment Progress', style: AppText.titleLg),
          const SizedBox(height: Gap.md),
          _TimelineStep(
            icon: Symbols.home,
            title: delivered ? 'Delivered' : 'Estimated Arrival',
            detail: delivered
                ? formatDate(order.deliveryDate)
                : 'Expected ${formatDate(order.deliveryDate)} by 8:00 PM',
            style: delivered ? _StepStyle.confirmed : _StepStyle.pending,
            isLast: events.isEmpty,
          ),
          for (var i = events.length - 1; i >= 0; i--)
            _TimelineStep(
              icon: _icons[i.clamp(0, _icons.length - 1)],
              title: events[i].title,
              detail: events[i].detail,
              time: formatDateTime(events[i].at),
              style: i == 0
                  ? _StepStyle.confirmed
                  : i == events.length - 1 && !delivered
                  ? _StepStyle.current
                  : _StepStyle.done,
              highlightTime: i == events.length - 1 && !delivered,
              isLast: i == 0,
            ),
        ],
      ),
    );
  }
}

enum _StepStyle { pending, current, done, confirmed }

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.icon,
    required this.title,
    required this.detail,
    required this.style,
    required this.isLast,
    this.time,
    this.highlightTime = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String? time;
  final _StepStyle style;
  final bool isLast;
  final bool highlightTime;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.onSurfaceVariant;
    final (fill, line, iconColor) = switch (style) {
      _StepStyle.pending => (
        AppColors.surfaceHigh,
        AppColors.outlineVariant,
        muted,
      ),
      _StepStyle.current => (
        AppColors.orange,
        AppColors.orange,
        AppColors.onOrange,
      ),
      _StepStyle.done => (
        AppColors.surfaceHigh,
        AppColors.orange,
        AppColors.orange,
      ),
      _StepStyle.confirmed => (
        AppColors.surfaceHigh,
        AppColors.success,
        AppColors.success,
      ),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: Border.all(color: line),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    margin: const EdgeInsets.symmetric(vertical: Gap.xs),
                    color: style == _StepStyle.pending
                        ? AppColors.outlineVariant
                        : AppColors.outline,
                  ),
                ),
            ],
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : Gap.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.titleMd.tint(
                      style == _StepStyle.pending ? muted : AppColors.white,
                    ),
                  ),
                  const SizedBox(height: Gap.xs),
                  Text(detail, style: AppText.bodySm.tint(muted)),
                  if (time != null) ...[
                    const SizedBox(height: Gap.xs),
                    Text(
                      time!,
                      style: AppText.monoSm.tint(
                        highlightTime ? AppColors.orange : muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
