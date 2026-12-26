import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_theme.dart';
import 'buttons.dart';
import 'common.dart';
import 'fill_page.dart';
import 'shop_page.dart';

/// Shared layout of the sign-in and registration screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.backLabel,
    required this.onBack,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.switchPrompt,
    required this.switchLabel,
    required this.onSwitch,
    required this.footer,
  });

  final String backLabel;
  final VoidCallback onBack;
  final String eyebrow;
  final String title;
  final String subtitle;
  final List<Widget> fields;
  final String switchPrompt;
  final String switchLabel;
  final VoidCallback onSwitch;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.onSurfaceVariant;
    return FillPage(
      top: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onBack,
                style: TextButton.styleFrom(
                  foregroundColor: muted,
                  padding: const EdgeInsets.symmetric(vertical: Gap.sm),
                ),
                icon: const Icon(Symbols.arrow_back, size: 16),
                label: Text(backLabel, style: AppText.labelMd.tint(muted)),
              ),
            ),
          ),
          const BrandLogo(size: 28),
        ],
      ),
      middle: SurfaceCard(
        padding: const EdgeInsets.all(Gap.xl),
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(eyebrow, style: AppText.labelMd.tint(AppColors.orange)),
              const SizedBox(height: Gap.xs),
              Semantics(
                header: true,
                child: Text(title, style: AppText.headlineLg),
              ),
              const SizedBox(height: Gap.xs),
              Text(subtitle, style: AppText.bodyMd.tint(muted)),
              const SizedBox(height: Gap.xl),
              ...fields,
              const HairLine(space: Gap.lg),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: Gap.xs,
                children: [
                  Text(switchPrompt, style: AppText.bodySm.tint(muted)),
                  TextLink(switchLabel, onPressed: onSwitch),
                ],
              ),
            ],
          ),
        ),
      ),
      bottom: Center(child: footer),
    );
  }
}

/// `/register` or `/login`, keeping the page to return to afterwards.
String authPath(String path, String? from) => Uri(
  path: path,
  queryParameters: from == null ? null : {'from': from},
).toString();

void finishAuth(BuildContext context, String? from) =>
    context.go(from != null && from.startsWith('/') ? from : '/home');
