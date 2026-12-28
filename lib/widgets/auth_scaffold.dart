import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import 'buttons.dart';
import 'common.dart';
import 'fill_page.dart';
import 'shop_page.dart';

/// Shared layout of the sign-in, registration and password screens.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.switchPrompt,
    required this.switchLabel,
    required this.onSwitch,
    this.notice,
    this.footer,
  });

  /// Small orange text above the title.
  final String eyebrow;

  /// The page heading.
  final String title;

  /// Text below the title.
  final String subtitle;

  /// The form's inputs and main button.
  final List<Widget> fields;

  /// Replaces the heading and the form once the form has been sent.
  final AuthNotice? notice;

  /// Question at the bottom, such as "New to BuySmart?".
  final String switchPrompt;

  /// Link after the question.
  final String switchLabel;

  /// Runs when that link is tapped.
  final VoidCallback onSwitch;

  /// Content at the bottom of the page; a security note when null.
  final Widget? footer;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final muted = AppColors.onSurfaceVariant;
    return FillPage(
      top: const Align(
        alignment: Alignment.centerLeft,
        child: BrandLogo(size: 28),
      ),
      middle: SurfaceCard(
        padding: const EdgeInsets.all(Gap.xl),
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notice != null)
                notice!
              else ...[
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
              ],
              const SizedBox(height: Gap.xl),
              const HairLine(space: 0),
              const SizedBox(height: 2),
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
      bottom: Center(
        child:
            footer ??
            Text(
              'Protected by BuySmart encrypted checkout',
              textAlign: TextAlign.center,
              style: AppText.bodySm.tint(muted),
            ),
      ),
    );
  }
}

/// Round icon, message and next step, shown after a form has been sent.
class AuthNotice extends StatelessWidget {
  const AuthNotice({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
    this.color = AppColors.orange,
    this.secondary,
  });

  /// Icon in the circle.
  final IconData icon;

  /// Colour of the icon and its circle.
  final Color color;

  /// Short heading.
  final String title;

  /// What happened.
  final String message;

  /// The main button.
  final Widget action;

  /// Link below the button.
  final Widget? secondary;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.md,
        children: [
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surfaceHigh,
                shape: BoxShape.circle,
                border: Border.all(color: color),
              ),
              child: Icon(icon, size: 24, color: color),
            ),
          ),
          Column(
            spacing: Gap.xs,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.headlineMd,
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppText.bodyMd.tint(AppColors.onSurfaceVariant),
              ),
            ],
          ),
          action,
          if (secondary != null) Center(child: secondary),
        ],
      ),
    );
  }
}

/// Goes back to the sign-in page, or opens it when there is none underneath.
void returnToLogin(BuildContext context, String? from) =>
    goBack(context, authPath('/login', from));

/// Adds [from], the page to return to after signing in, to [path].
String authPath(String path, String? from) => Uri(
  path: path,
  queryParameters: from == null ? null : {'from': from},
).toString();

/// After signing in, opens [from], or Home when there is none.
void finishAuth(BuildContext context, String? from) =>
    context.go(from != null && from.startsWith('/') ? from : '/home');
