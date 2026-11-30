import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_brand_logo.dart';
import 'login_screen.dart';

/// Cinematic Splash Screen introducing Y eCard brand identity with smooth entrance.
class SplashScreen extends StatefulWidget {
  final Duration duration;

  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 2200),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _scaleAnimation = Tween<double>(begin: 0.65, end: 1.0).animate(curved);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.12),
      end: Offset.zero,
    ).animate(curved);

    _controller.forward();

    // Navigate smoothly to LoginScreen upon splash completion
    Future<void>.delayed(widget.duration, () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        SmoothPageRoute<void>(
          page: const LoginScreen(),
          duration: const Duration(milliseconds: 450),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final layout = ResponsiveLayout.of(context);

    final backgroundColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: child,
                  ),
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Emblem with soft glowing gradient
                AppBrandLogo(
                  size: layout.scaleWidth(88, minFactor: 0.85, maxFactor: 1.25),
                  fontSize: layout.scaleWidth(48, minFactor: 0.85, maxFactor: 1.25),
                  borderRadius: 24,
                ),
                SizedBox(height: layout.itemSpacing),

                // Brand Title
                Text(
                  'Y eCard',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    fontSize: layout.scaledFontSize(28),
                  ),
                ),
                const SizedBox(height: 6),

                // Subtitle
                Text(
                  'بوابة البطاقات الرقمية والشحن الفوري',
                  style: TextStyle(
                    fontSize: layout.scaledFontSize(14),
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                SizedBox(height: layout.sectionSpacing),

                // Subtle progress indicator
                SizedBox(
                  width: 32,
                  height: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: const LinearProgressIndicator(
                      backgroundColor: Colors.transparent,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.emeraldMint,
                      ),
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