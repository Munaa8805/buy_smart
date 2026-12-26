import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Page without navigation: [top] and [bottom] sit at the edges with [middle]
/// centred between them, scrolling when the content doesn't fit.
class FillPage extends StatelessWidget {
  const FillPage({
    super.key,
    required this.top,
    required this.middle,
    required this.bottom,
  });

  final Widget top;
  final Widget middle;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Gap.lg,
                      vertical: Gap.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        top,
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: Gap.xl),
                          child: middle,
                        ),
                        bottom,
                      ],
                    ),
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
