import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_theme.dart';

/// Full-width pill used for a screen's main actions.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.white = false,
    this.tonal = false,
    this.busy = false,
  });

  /// Text on the button.
  final String label;

  /// Runs on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// Icon before the text.
  final IconData? leading;

  /// Icon after the text.
  final IconData? trailing;

  /// White instead of orange.
  final bool white;

  /// Dark with a thin outline instead of orange.
  final bool tonal;

  /// Shows progress and ignores taps.
  final bool busy;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Button colour, then text and icon colour.
    final (background, foreground) = tonal
        ? (AppColors.surfaceHigh, AppColors.white)
        : white
        ? (AppColors.white, AppColors.onWhite)
        : (AppColors.orange, AppColors.onOrange);
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        side: tonal ? const BorderSide(color: AppColors.outlineVariant) : null,
        foregroundColor: foreground,
        disabledBackgroundColor: AppColors.surfaceHighest,
        disabledForegroundColor: AppColors.onSurfaceVariant,
        minimumSize: const Size(0, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.symmetric(
          horizontal: Gap.lg,
          vertical: Gap.md,
        ),
        shape: const StadiumBorder(),
        textStyle: AppText.labelLg,
        animationDuration: Motion.stateChange,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (busy)
            const Padding(
              padding: EdgeInsets.only(right: Gap.sm),
              child: SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            )
          else if (leading != null)
            Padding(
              padding: const EdgeInsets.only(right: Gap.sm),
              child: Icon(leading, size: 18),
            ),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(left: Gap.sm),
              child: Icon(trailing, size: 18),
            ),
        ],
      ),
    );
  }
}

/// Colour choices for [SmallPill].
enum SmallPillStyle { orange, white, tonal, outlined, quiet }

/// Compact pill for actions inside cards.
class SmallPill extends StatelessWidget {
  const SmallPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = SmallPillStyle.orange,
    this.leading,
    this.trailing,
  });

  /// Text on the button.
  final String label;

  /// Runs on a tap; null disables the button.
  final VoidCallback? onPressed;

  /// Which colours to use.
  final SmallPillStyle style;

  /// Icon before the text.
  final IconData? leading;

  /// Icon after the text.
  final IconData? trailing;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Background, text and outline colours.
    final (background, foreground, line) = switch (style) {
      _ when onPressed == null => (
        AppColors.surfaceLowest,
        AppColors.outline,
        AppColors.outlineVariant,
      ),
      SmallPillStyle.orange => (AppColors.orange, AppColors.onOrange, null),
      SmallPillStyle.white => (AppColors.white, AppColors.onWhite, null),
      SmallPillStyle.tonal => (AppColors.surfaceHigh, AppColors.orange, null),
      SmallPillStyle.outlined => (
        AppColors.surfaceHigh,
        AppColors.orange,
        AppColors.orange,
      ),
      SmallPillStyle.quiet => (
        AppColors.surfaceHigh,
        AppColors.onSurfaceVariant,
        AppColors.outlineVariant,
      ),
    };
    return Material(
      color: background,
      shape: StadiumBorder(
        side: line == null ? BorderSide.none : BorderSide(color: line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[
                Icon(leading, size: 14, color: foreground),
                const SizedBox(width: Gap.xs),
              ],
              Flexible(
                child: Text(label, style: AppText.labelMd.tint(foreground)),
              ),
              if (trailing != null) ...[
                const SizedBox(width: Gap.xs),
                Icon(trailing, size: 14, color: foreground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Round button with only an icon.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.white,
    this.filled = false,
    this.size = 40,
    this.bordered = true,
  });

  /// The icon to show.
  final IconData icon;

  /// Name for screen readers, also shown on a long press.
  final String label;

  /// Runs on a tap.
  final VoidCallback onPressed;

  /// Colour of the icon.
  final Color color;

  /// Whether the icon is solid instead of outlined.
  final bool filled;

  /// Width and height of the button.
  final double size;

  /// Whether to draw a thin outline.
  final bool bordered;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      style: IconButton.styleFrom(
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: AppColors.surfaceHigh,
        side: bordered
            ? const BorderSide(color: AppColors.outlineVariant)
            : null,
      ),
      icon: Icon(icon, size: size / 2, color: color, fill: filled ? 1 : 0),
    );
  }
}

/// Orange inline link.
class TextLink extends StatelessWidget {
  const TextLink(this.label, {super.key, required this.onPressed, this.color});

  /// The link's text.
  final String label;

  /// Runs on a tap.
  final VoidCallback onPressed;

  /// Text colour; orange when null.
  final Color? color;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            label,
            style: AppText.labelMd.tint(color ?? AppColors.orange),
          ),
        ),
      ),
    );
  }
}

/// Selectable filter chip.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.icon,
    this.selectedColor = AppColors.orange,
  });

  /// Text on the chip.
  final String label;

  /// Whether this filter is on.
  final bool selected;

  /// Runs on a tap.
  final VoidCallback onPressed;

  /// Icon before the text.
  final IconData? icon;

  /// Background colour while selected.
  final Color selectedColor;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? selectedColor : AppColors.surfaceHigh,
        animationDuration: Motion.stateChange,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? selectedColor : AppColors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.lg,
              vertical: Gap.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? AppColors.onWhite : AppColors.orange,
                  ),
                  const SizedBox(width: Gap.xs),
                ],
                Text(
                  label,
                  style: AppText.labelMd.tint(
                    selected ? AppColors.onOrange : AppColors.white,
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

/// The minus, number and plus control.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.max,
    required this.onChanged,
    this.min = 1,
    this.height = 38,
  });

  /// The number shown.
  final int quantity;

  /// Lowest number allowed.
  final int min;

  /// Highest number allowed.
  final int max;

  /// Receives the new number.
  final ValueChanged<int> onChanged;

  /// Height of the control.
  final double height;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Draws the minus or plus button. [next] is the number it leads to.
    Widget button(IconData icon, String label, int next, bool enabled) {
      return IconButton(
        onPressed: enabled ? () => onChanged(next) : null,
        tooltip: label,
        iconSize: 18,
        style: IconButton.styleFrom(
          fixedSize: Size.square(height - 2),
          minimumSize: Size.square(height - 2),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: AppColors.white,
          disabledForegroundColor: AppColors.outlineVariant,
        ),
        icon: Icon(icon),
      );
    }

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: AppColors.surfaceHigh,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.xs, vertical: 1),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(
              Symbols.remove,
              'Decrease quantity',
              quantity - 1,
              quantity > min,
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 26),
              child: Text(
                '$quantity',
                textAlign: TextAlign.center,
                semanticsLabel: 'Quantity $quantity',
                style: AppText.monoMd,
              ),
            ),
            button(
              Symbols.add,
              'Increase quantity',
              quantity + 1,
              quantity < max,
            ),
          ],
        ),
      ),
    );
  }
}

/// On/off switch in the brand colours.
class BrandSwitch extends StatelessWidget {
  const BrandSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  /// Whether the switch is on.
  final bool value;

  /// Receives the new position.
  final ValueChanged<bool> onChanged;

  /// Name for screen readers.
  final String label;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      toggled: value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: AnimatedContainer(
            duration: Motion.stateChange,
            width: 44,
            height: 24,
            padding: const EdgeInsets.all(4),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: ShapeDecoration(
              color: value ? AppColors.orange : AppColors.surfaceHighest,
              shape: const StadiumBorder(),
            ),
            child: const SizedBox.square(
              dimension: 16,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
