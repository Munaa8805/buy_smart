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
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leading;
  final IconData? trailing;
  final bool white;

  /// Shows progress and ignores taps.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final foreground = white ? AppColors.onWhite : AppColors.onOrange;
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: white ? AppColors.white : AppColors.orange,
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

enum SmallPillStyle { orange, white, tonal }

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

  final String label;
  final VoidCallback onPressed;
  final SmallPillStyle style;
  final IconData? leading;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (style) {
      SmallPillStyle.orange => (AppColors.orange, AppColors.onOrange),
      SmallPillStyle.white => (AppColors.white, AppColors.onWhite),
      SmallPillStyle.tonal => (AppColors.surfaceHigh, AppColors.orange),
    };
    return Material(
      color: background,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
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

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final bool filled;
  final double size;
  final bool bordered;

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

  final String label;
  final VoidCallback onPressed;
  final Color? color;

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

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color selectedColor;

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

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.max,
    required this.onChanged,
    this.min = 1,
    this.height = 38,
  });

  final int quantity;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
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

class BrandSwitch extends StatelessWidget {
  const BrandSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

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
