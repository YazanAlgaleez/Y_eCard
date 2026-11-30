import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../utils/app_animations.dart';

/// An interactive copy button that displays a smooth visual confirmation state
/// (Copy Icon/Text -> Checkmark / "تم النسخ") with fade & slide transitions.
class CopyBadgeButton extends StatefulWidget {
  final String textToCopy;
  final String defaultLabel;
  final String copiedLabel;
  final bool showLabel;
  final EdgeInsetsGeometry padding;

  const CopyBadgeButton({
    super.key,
    required this.textToCopy,
    this.defaultLabel = 'نسخ',
    this.copiedLabel = 'تم النسخ',
    this.showLabel = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  State<CopyBadgeButton> createState() => _CopyBadgeButtonState();
}

class _CopyBadgeButtonState extends State<CopyBadgeButton> {
  bool _isCopied = false;

  void _handleCopy() async {
    if (_isCopied) return;

    await Clipboard.setData(ClipboardData(text: widget.textToCopy));
    if (!mounted) return;

    setState(() => _isCopied = true);

    Future.delayed(const Duration(milliseconds: 1300), () {
      if (mounted) {
        setState(() => _isCopied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final normalBg = isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;
    final normalBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final normalColor = theme.textTheme.bodyMedium?.color ?? AppColors.lightTextPrimary;

    final copiedBg = AppColors.emeraldMint.withValues(alpha: 0.16);
    final copiedBorder = AppColors.emeraldMint.withValues(alpha: 0.4);
    const copiedColor = AppColors.emeraldMint;

    return AnimatedPressCard(
      onTap: _handleCopy,
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: _isCopied ? copiedBg : normalBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _isCopied ? copiedBorder : normalBorder,
            width: 1.0,
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.25),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: _isCopied
              ? Row(
                  key: const ValueKey('copied'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: copiedColor,
                    ),
                    if (widget.showLabel) ...[
                      const SizedBox(width: 4),
                      Text(
                        widget.copiedLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: copiedColor,
                        ),
                      ),
                    ],
                  ],
                )
              : Row(
                  key: const ValueKey('idle'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.copy_rounded,
                      size: 14,
                      color: normalColor,
                    ),
                    if (widget.showLabel) ...[
                      const SizedBox(width: 4),
                      Text(
                        widget.defaultLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: normalColor,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
