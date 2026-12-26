import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/fill_page.dart';
import '../widgets/shop_page.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productCount = context.read<ShopModel>().products.length;
    void browse() => context.go('/home');

    return FillPage(
      top: Row(
        children: [
          const Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: BrandLogo(size: 40),
            ),
          ),
          TextLink(
            'Skip',
            color: AppColors.onSurfaceVariant,
            onPressed: browse,
          ),
        ],
      ),
      middle: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SurfaceCard(
            child: Row(
              children: [
                const ProductThumb(
                  'assets/images/headphones.jpg',
                  size: 96,
                  radius: Radii.lg,
                ),
                const SizedBox(width: Gap.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Curated Tech Store',
                        style: AppText.labelSm.tint(AppColors.orange),
                      ),
                      const SizedBox(height: Gap.xs),
                      Text('Audio, Wearables & Carry', style: AppText.titleMd),
                      const SizedBox(height: Gap.xs),
                      Text(
                        'Live inventory · $productCount drops',
                        style: AppText.monoSm.tint(AppColors.success),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text('Shop Smarter, Not Louder.', style: AppText.displayMobile),
          const SizedBox(height: Gap.md),
          Text(
            'BuySmart is your streamlined mobile storefront for everyday tech, '
            'studio audio, and workspace essentials.',
            style: AppText.bodyLg.tint(AppColors.onSurface),
          ),
          const SizedBox(height: Gap.md),
          SurfaceCard(
            radius: Radii.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Our Goal', style: AppText.labelMd.tint(AppColors.orange)),
                const SizedBox(height: Gap.xs),
                Text(
                  'Help you compare real specs, check transparent stock counts, '
                  'and go from discovery to checkout in seconds—with zero '
                  'visual clutter.',
                  style: AppText.bodyMd.tint(AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          const _Benefit(
            Symbols.inventory_2,
            'Real-time stock visibility on every product',
          ),
          const SizedBox(height: Gap.sm),
          const _Benefit(
            Symbols.star,
            'Verified buyer ratings and clear hardware specs',
          ),
        ],
      ),
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillButton(
            label: 'Get Started',
            trailing: Symbols.arrow_forward,
            onPressed: browse,
          ),
          const SizedBox(height: Gap.md),
          PillButton(
            label: 'Sign In',
            white: true,
            onPressed: () => context.push('/login'),
          ),
        ],
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Icon(icon, size: 16, color: AppColors.orange),
        ),
        const SizedBox(width: Gap.md),
        Expanded(child: Text(text, style: AppText.bodyMd)),
      ],
    );
  }
}
