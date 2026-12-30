import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Standardized back button (`Icons.arrow_back_ios_new_rounded`, `18px`, `#0F172A`)
/// inside a subtle `36x36` tap target for all secondary screens.
class PharmaBackButton extends StatelessWidget {
  const PharmaBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 36,
        height: 36,
        child: IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: AppTokens.textPrimary,
          ),
        ),
      ),
    );
  }
}
