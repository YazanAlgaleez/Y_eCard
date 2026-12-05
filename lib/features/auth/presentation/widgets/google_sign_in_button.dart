import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/responsive_layout.dart';

/// Outlined button for Google Sign-In with loading/disabled protection.
class GoogleSignInButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;

  const GoogleSignInButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final layout = ResponsiveLayout.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: layout.minTouchTarget,
      ),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor:
              isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 13),
        ),
        onPressed: isLoading ? null : onPressed,
        icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
        label: Text(
          'تسجيل الدخول عبر Google',
          style: TextStyle(
            fontSize: layout.scaledFontSize(14),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
