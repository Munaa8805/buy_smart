import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../data/sample_data.dart';
import '../format.dart';
import '../models/account.dart';
import '../models/order.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/forms.dart';
import '../widgets/shop_page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopModel>();
    final user = shop.user;
    return ShopPage.column(
      tab: ShopTab.profile,
      header: const BrandHeader(),
      children: user == null ? _guest(context) : _account(context, shop, user),
    );
  }

  List<Widget> _guest(BuildContext context) => [
    EmptyState(
      icon: Symbols.person,
      title: 'You’re Browsing as a Guest',
      message: 'Sign in to check out, track orders, and save your address.',
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.md,
        children: [
          PillButton(label: 'Sign In', onPressed: () => context.push('/login')),
          PillButton(
            label: 'Create Account',
            white: true,
            onPressed: () => context.push('/register'),
          ),
        ],
      ),
    ),
    const SizedBox(height: Gap.xl),
    Text('Other', style: AppText.titleLg),
    const SizedBox(height: Gap.sm),
    _MenuCard([_helpRow(context)]),
  ];

  List<Widget> _account(BuildContext context, ShopModel shop, AppUser user) {
    final address = shop.address;
    final muted = AppColors.onSurfaceVariant;
    final transit = shop.countOrders(OrderStatus.inTransit);
    final delivered = shop.countOrders(OrderStatus.delivered);

    return [
      _UserCard(user),
      const SizedBox(height: Gap.xl),
      Text('Shipping Address', style: AppText.titleLg),
      const SizedBox(height: Gap.sm),
      SurfaceCard(
        radius: Radii.lg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Symbols.location_on,
                  size: 20,
                  color: AppColors.orange,
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        address == null ? 'No address yet' : 'Home · Default',
                        style: AppText.titleMd,
                      ),
                      const SizedBox(height: Gap.xs),
                      Text(
                        address == null
                            ? 'Add one to check out faster.'
                            : '${address.streetLine}\n${address.city}',
                        style: AppText.bodyMd.tint(muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            SmallPill(
              label: address == null ? 'Add Address' : 'Edit Address',
              style: SmallPillStyle.tonal,
              onPressed: () => editAddress(context, shop),
            ),
          ],
        ),
      ),
      const SizedBox(height: Gap.xl),
      Text('Settings', style: AppText.titleLg),
      const SizedBox(height: Gap.sm),
      _MenuCard([
        _MenuRow(
          icon: Symbols.notifications,
          title: 'Order & Restock Alerts',
          subtitle:
              'Push notifications ${shop.alertsEnabled ? 'enabled' : 'off'}',
          trailing: BrandSwitch(
            label: 'Order and restock alerts',
            value: shop.alertsEnabled,
            onChanged: shop.setAlertsEnabled,
          ),
        ),
        _MenuRow(
          icon: Symbols.receipt_long,
          title: 'Order History',
          subtitle: '$transit in transit · $delivered delivered',
          onTap: () => context.push('/orders'),
        ),
        _MenuRow(
          icon: Symbols.credit_card,
          title: 'Payment Methods',
          subtitle: shop.defaultCard?.label ?? 'Add a card',
          monoSubtitle: shop.defaultCard != null,
          onTap: () => context.push('/cards'),
        ),
      ]),
      const SizedBox(height: Gap.xl),
      Text('Other', style: AppText.titleLg),
      const SizedBox(height: Gap.sm),
      _MenuCard([
        _helpRow(context),
        _MenuRow(
          icon: Symbols.person_add,
          iconColor: muted,
          title: 'Create Another Account',
          onTap: () => context.push('/register'),
        ),
        _MenuRow(
          icon: Symbols.logout,
          iconColor: AppColors.error,
          title: 'Sign Out',
          titleColor: AppColors.error,
          onTap: shop.signOut,
        ),
      ]),
    ];
  }

  Widget _helpRow(BuildContext context) => _MenuRow(
    icon: Symbols.help,
    iconColor: AppColors.onSurfaceVariant,
    title: 'Help & Support',
    onTap: () => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _HelpSheet(),
    ),
  );
}

class _UserCard extends StatelessWidget {
  const _UserCard(this.user);

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    // The sample photo and membership belong to the demo shopper only.
    final isDemo = user.email == demoUser.email;
    return SurfaceCard(
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(
              color: AppColors.surfaceHigh,
              shape: BoxShape.circle,
            ),
            foregroundDecoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.orange, width: 2),
            ),
            child: isDemo
                ? Image.asset(
                    'assets/images/avatar.jpg',
                    fit: BoxFit.cover,
                    cacheWidth: 200,
                    excludeFromSemantics: true,
                  )
                : Text(
                    user.name.characters.firstOrNull ?? '?',
                    style: AppText.headlineLg.tint(AppColors.orange),
                  ),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: AppText.headlineMd),
                const SizedBox(height: 2),
                Text(
                  '@${user.username}',
                  style: AppText.monoSm.tint(AppColors.orange),
                ),
                const SizedBox(height: Gap.xs),
                Text(
                  user.email,
                  style: AppText.bodySm.tint(AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (isDemo)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Gap.md,
                vertical: Gap.xs,
              ),
              decoration: const ShapeDecoration(
                color: AppColors.white,
                shape: StadiumBorder(),
              ),
              child: Text(
                'Pro Member',
                style: AppText.labelSm.tint(AppColors.onWhite),
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      radius: Radii.lg,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const HairLine(space: 0),
            row,
          ],
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    this.iconColor = AppColors.orange,
    this.titleColor = AppColors.white,
    this.subtitle,
    this.monoSubtitle = false,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final Color titleColor;
  final String? subtitle;
  final bool monoSubtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleStyle = monoSubtitle ? AppText.monoSm : AppText.bodySm;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              Icon(icon, size: 24, color: iconColor),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.titleMd.tint(titleColor)),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: subtitleStyle.tint(AppColors.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.sm),
              trailing ??
                  const Icon(
                    Symbols.chevron_right,
                    size: 24,
                    color: AppColors.onSurfaceVariant,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet();

  static final _answers = {
    'How much is delivery?':
        'Every order ships for a flat ${formatMoney(CartTotals.deliveryCents)}.',
    'Where is my order?':
        'Open Order History in your profile and choose Track Order.',
    'Is my card saved?':
        'Only the cardholder, expiry date and last four digits are kept.',
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Help & Support', style: AppText.headlineMd),
          for (final MapEntry(:key, :value) in _answers.entries) ...[
            const SizedBox(height: Gap.lg),
            Text(key, style: AppText.titleMd),
            const SizedBox(height: Gap.xs),
            Text(value, style: AppText.bodyMd.tint(AppColors.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}
