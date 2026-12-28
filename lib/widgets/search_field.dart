import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../theme/app_theme.dart';

/// Rounded search box with a search button.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onSubmitted,
    this.onChanged,
  });

  /// Holds the typed text.
  final TextEditingController controller;

  /// Example shown while the box is empty.
  final String hint;

  /// Runs when the search is sent.
  final ValueChanged<String> onSubmitted;

  /// Runs on each key press.
  final ValueChanged<String>? onChanged;

  /// Draws this widget.
  @override
  Widget build(BuildContext context) {
    // Makes the pill-shaped outline.
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.full),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      style: AppText.bodyMd,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        enabledBorder: border(AppColors.outlineVariant),
        focusedBorder: border(AppColors.orange),
        prefixIcon: const Icon(Symbols.search, size: 22),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: Gap.lg),
          child: IconButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              onSubmitted(controller.text);
            },
            tooltip: 'Search',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: AppColors.onOrange,
              fixedSize: const Size.square(32),
              minimumSize: const Size.square(32),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Symbols.arrow_forward, size: 18),
          ),
        ),
        suffixIconConstraints: const BoxConstraints(minHeight: 32),
      ),
    );
  }
}
