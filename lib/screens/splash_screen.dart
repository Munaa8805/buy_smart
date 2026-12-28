import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../state/shop_model.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/shop_page.dart';

/// The welcome page: three slides to swipe or step through.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Creates the state that holds this widget's changing data.
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

/// Remembers which slide is showing.
class _SplashScreenState extends State<SplashScreen> {
  /// Number of slides.
  static const _slideCount = 3;

  /// Moves between the slides.
  final _pages = PageController();

  /// The slide showing now, counting from 0.
  int _current = 0;

  /// Cleans up when the widget closes.
  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Opens Home without signing in.
  void _browse() => context.go('/home');

  /// Slides to [index], or jumps there when animations are turned off.
  void _goTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: Motion.surfaceEnter,
        curve: Motion.enterCurve,
      );
    }
  }

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final isLast = _current == _slideCount - 1;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.lg,
                    Gap.xl + Gap.sm,
                    Gap.lg,
                    0,
                  ),
                  child: const Align(
                    alignment: Alignment.centerLeft,
                    child: BrandLogo(size: 36),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (index) => setState(() => _current = index),
                    children: const [
                      _GearSlide(),
                      _CompareSlide(),
                      _TrackSlide(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.lg,
                    Gap.sm,
                    Gap.lg,
                    Gap.xl,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: TextLink(
                            'Skip',
                            color: AppColors.onSurfaceVariant,
                            onPressed: _browse,
                          ),
                        ),
                      ),
                      for (var i = 0; i < _slideCount; i++)
                        _StepDot(
                          label: 'Step ${i + 1} of $_slideCount',
                          active: i == _current,
                          onPressed: () => _goTo(i),
                        ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _ArrowButton(
                            label: isLast ? 'Enter BuySmart' : 'Next',
                            onPressed: isLast
                                ? _browse
                                : () => _goTo(_current + 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Slide 1: three fanned product cards above the text.
class _GearSlide extends StatelessWidget {
  const _GearSlide();

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    final headphones = context.select(
      (ShopModel shop) => shop.productById('AUD-PULSE-ANC'),
    );
    return _Slide(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 280,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Transform.translate(
                  offset: const Offset(-128, 12),
                  child: const _PhotoCard(
                    'keyboard',
                    width: 160,
                    height: 208,
                    degrees: -12,
                  ),
                ),
                Transform.translate(
                  offset: const Offset(128, 16),
                  child: const _PhotoCard(
                    'smartwatch',
                    width: 160,
                    height: 208,
                    degrees: 12,
                  ),
                ),
                _PhotoCard(
                  'headphones',
                  width: 192,
                  height: 240,
                  color: AppColors.surfaceHigh,
                  border: const BorderSide(color: AppColors.orange, width: 2),
                  caption: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.sm,
                      vertical: Gap.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pulse ANC',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelMd,
                          ),
                        ),
                        if (headphones != null)
                          Text(
                            formatMoneyShort(headphones.priceCents),
                            style: AppText.monoSm.tint(AppColors.orange),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Headline(
                  'Elevate Your Setup\nWith ',
                  accent: 'Smart Gear',
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  'Discover curated studio audio, wearables, and workspace '
                  'essentials with transparent specs and live stock.',
                  style: AppText.bodyMd.tint(AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 2: text at the left, with two tilted photos centred below it.
class _CompareSlide extends StatelessWidget {
  const _CompareSlide();

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return _Slide(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Headline(
            'Compare Specs.\nCheck Live Stock.\n',
            accent: 'Shop Smarter.',
          ),
          const SizedBox(height: Gap.lg),
          // Padding, not a maximum width: _Slide ignores a maximum width when it
          // measures the text, and large text would then overflow.
          Padding(
            padding: const EdgeInsets.only(right: 36),
            child: Text(
              'Zero visual clutter. Real hardware ratings and instant '
              'availability on every drop.',
              style: AppText.bodyLg.tint(AppColors.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: Gap.xl + Gap.lg),
          const Center(
            child: SizedBox(
              width: 256,
              height: 224,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: _PhotoCard(
                      'speaker',
                      width: 176,
                      height: 176,
                      degrees: 6,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    bottom: Gap.lg,
                    child: _PhotoCard(
                      'earbuds',
                      width: 144,
                      height: 144,
                      degrees: -12,
                      color: AppColors.surfaceHigh,
                      border: BorderSide(color: AppColors.orange),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 3: one large photo with two small ones on its corners.
class _TrackSlide extends StatelessWidget {
  const _TrackSlide();

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return _Slide(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // The width limit keeps the small photos touching the large one.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: const SizedBox(
              width: double.infinity,
              height: 280,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  _PhotoCard(
                    'backpack',
                    width: 224,
                    height: 256,
                    padding: Gap.sm,
                  ),
                  Positioned(
                    top: Gap.sm,
                    right: Gap.sm,
                    child: _PhotoCard(
                      'charger',
                      width: 80,
                      height: 80,
                      degrees: 6,
                      color: AppColors.surfaceHigh,
                      border: BorderSide(color: AppColors.orange),
                    ),
                  ),
                  Positioned(
                    bottom: Gap.sm,
                    left: Gap.sm,
                    child: _PhotoCard(
                      'mouse',
                      width: 80,
                      height: 80,
                      degrees: -6,
                      color: AppColors.surfaceHigh,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
          const _Headline(
            'Save Favorites\n& ',
            accent: 'Track Orders',
            align: TextAlign.center,
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'Fast Visa checkout, saved wishlists, and live shipment '
            'milestones in one place.',
            textAlign: TextAlign.center,
            style: AppText.bodyMd.tint(AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Fills the space of one slide, and scrolls when the content doesn't fit.
class _Slide extends StatelessWidget {
  const _Slide({required this.child});

  /// Content of the slide.
  final Widget child;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(padding: const EdgeInsets.all(Gap.lg), child: child),
        ),
      ],
    );
  }
}

/// A slide's heading, ending in orange words.
class _Headline extends StatelessWidget {
  const _Headline(
    this.text, {
    required this.accent,
    this.align = TextAlign.start,
  });

  /// The white words.
  final String text;

  /// The orange words at the end.
  final String accent;

  /// Side the text lines up with.
  final TextAlign align;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            TextSpan(
              text: accent,
              style: const TextStyle(color: AppColors.orange),
            ),
          ],
        ),
        textAlign: align,
        style: AppText.displayMobile,
      ),
    );
  }
}

/// A framed product photo that can be tilted.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard(
    this.photo, {
    required this.width,
    required this.height,
    this.degrees = 0,
    this.padding = Gap.xs,
    this.color = AppColors.surfaceContainer,
    this.border = const BorderSide(color: AppColors.outlineVariant),
    this.caption,
  });

  /// Name of the built-in photo to show.
  final String photo;

  /// Width of the card.
  final double width;

  /// Height of the card.
  final double height;

  /// Tilt; positive turns clockwise.
  final double degrees;

  /// Space between the frame and the photo.
  final double padding;

  /// Colour of the frame.
  final Color color;

  /// The outline.
  final BorderSide border;

  /// Content below the photo.
  final Widget? caption;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // The photos are square, so the longer side decides the size to load.
    final pixels =
        math.max(width, height) * MediaQuery.devicePixelRatioOf(context);
    return Transform.rotate(
      angle: degrees * math.pi / 180,
      child: Container(
        width: width,
        height: height,
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(Radii.xl),
          border: Border.fromBorderSide(border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.xl - padding),
                child: Image.asset(
                  'assets/images/$photo.jpg',
                  fit: BoxFit.cover,
                  cacheWidth: pixels.round(),
                  excludeFromSemantics: true,
                ),
              ),
            ),
            ?caption,
          ],
        ),
      ),
    );
  }
}

/// Round orange button with an arrow.
class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.label, required this.onPressed});

  /// Width and height of the button.
  static const double size = 48;

  /// Name for screen readers, also shown on a long press.
  final String label;

  /// Runs on a tap.
  final VoidCallback onPressed;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(size),
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.onOrange,
      ),
      icon: const Icon(Symbols.arrow_forward, size: 20),
    );
  }
}

/// One step of the progress dots; the active one is a wide orange pill.
class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.label,
    required this.active,
    required this.onPressed,
  });

  /// Name for screen readers.
  final String label;

  /// Whether this step is showing.
  final bool active;

  /// Runs on a tap.
  final VoidCallback onPressed;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        // The padding makes the small dot easier to tap.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 20),
          child: AnimatedContainer(
            duration: Motion.stateChange,
            width: active ? 24 : 8,
            height: 8,
            decoration: ShapeDecoration(
              color: active ? AppColors.orange : AppColors.surfaceHighest,
              shape: const StadiumBorder(),
            ),
          ),
        ),
      ),
    );
  }
}
