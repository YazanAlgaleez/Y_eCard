import 'package:flutter/material.dart';

/// Reusable smooth animations, curves, durations, and interactive touch widgets.
abstract final class AppAnimations {
  // Durations
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration pageTransition = Duration(milliseconds: 350);
  static const Duration entrance = Duration(milliseconds: 420);
  static const Duration shimmer = Duration(milliseconds: 1800);

  // Curves
  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve springPressCurve = Curves.easeOutBack;
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;
}

/// A custom page route builder providing a cinematic fade & slide transition.
class SmoothPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SmoothPageRoute({
    required this.page,
    super.settings,
    Duration duration = AppAnimations.pageTransition,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: AppAnimations.defaultCurve,
            );

            return FadeTransition(
              opacity: curvedAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.06, 0.04),
                  end: Offset.zero,
                ).animate(curvedAnimation),
                child: child,
              ),
            );
          },
        );
}

/// Tactile spring-like press feedback wrapper for cards, tiles, and clickable items.
class AnimatedPressCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const AnimatedPressCard({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.94,
  });

  @override
  State<AnimatedPressCard> createState() => _AnimatedPressCardState();
}

class _AnimatedPressCardState extends State<AnimatedPressCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: AppAnimations.fast,
        curve: _isPressed ? Curves.easeInQuad : AppAnimations.springPressCurve,
        child: widget.child,
      ),
    );
  }
}

/// Backward compatibility alias for AnimatedPressCard
typedef InteractiveScaleBounce = AnimatedPressCard;

/// Staggered Entrance animation for lists and grids.
/// Each element slides up from an offset (Offset(0, 0.18)), scales up from 0.92 to 1.0,
/// and fades in with a progressive delay (50ms - 70ms per item index).
class StaggeredEntranceItem extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration itemDelay;
  final Duration duration;

  const StaggeredEntranceItem({
    super.key,
    required this.child,
    required this.index,
    this.itemDelay = const Duration(milliseconds: 60),
    this.duration = AppAnimations.entrance,
  });

  @override
  State<StaggeredEntranceItem> createState() => _StaggeredEntranceItemState();
}

class _StaggeredEntranceItemState extends State<StaggeredEntranceItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppAnimations.defaultCurve,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(curved);
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(curved);

    final delay = widget.itemDelay * widget.index;
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Backward compatibility alias for single items
typedef FadeSlideTransitionWidget = StaggeredEntranceItem;

/// Subtle looping shimmer beam effect for primary banners and prominent CTA buttons.
class ShimmerSweepEffect extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Color shimmerColor;

  const ShimmerSweepEffect({
    super.key,
    required this.child,
    this.duration = AppAnimations.shimmer,
    this.shimmerColor = Colors.white,
  });

  @override
  State<ShimmerSweepEffect> createState() => _ShimmerSweepEffectState();
}

class _ShimmerSweepEffectState extends State<ShimmerSweepEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            final progress = _controller.value;
            final width = bounds.width;
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [
                (progress - 0.3).clamp(0.0, 1.0),
                progress.clamp(0.0, 1.0),
                (progress + 0.3).clamp(0.0, 1.0),
              ],
              colors: [
                Colors.transparent,
                widget.shimmerColor.withValues(alpha: 0.28),
                Colors.transparent,
              ],
            ).createShader(Rect.fromLTWH(0, 0, width, bounds.height));
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Smooth rolling animated counter for currency amounts and prices.
class AnimatedPriceText extends StatelessWidget {
  final double targetPrice;
  final String currency;
  final TextStyle? style;
  final Duration duration;

  const AnimatedPriceText({
    super.key,
    required this.targetPrice,
    required this.currency,
    this.style,
    this.duration = const Duration(milliseconds: 320),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: targetPrice, end: targetPrice),
      duration: duration,
      curve: AppAnimations.defaultCurve,
      builder: (context, value, child) {
        return Text(
          '${value.toStringAsFixed(2)} $currency',
          style: style,
        );
      },
    );
  }
}
