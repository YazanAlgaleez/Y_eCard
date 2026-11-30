import 'package:flutter/material.dart';

/// Shared top bar with a back navigation button and screen title or custom title widget.
class ScreenBackHeader extends StatelessWidget {
  final String title;
  final Widget? titleWidget;
  final VoidCallback? onBackPressed;

  const ScreenBackHeader({
    super.key,
    required this.title,
    this.titleWidget,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBackPressed ?? () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: titleWidget ??
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
        ),
      ],
    );
  }
}
