import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_animations.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/widgets/app_brand_logo.dart';
import '../../../store/screens/home_screen.dart';
import '../../logic/cubit/auth_cubit.dart';
import '../../logic/cubit/auth_state.dart';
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

    // Navigate smoothly based on authentication state upon splash completion
    Future<void>.delayed(widget.duration, () {
      if (!mounted) return;
      final authState = context.read<AuthCubit>().state;
      final isAuthenticated = authState is AuthAuthenticated ||
          FirebaseAuth.instance.currentUser != null;

      Navigator.of(context).pushReplacement(
        SmoothPageRoute<void>(
          page: isAuthenticated ? const HomeScreen() : const LoginScreen(),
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

    final backgroundColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;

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
                AppBrandLogo(
                  size: layout.scaleWidth(88, minFactor: 0.85, maxFactor: 1.25),
                  fontSize:
                      layout.scaleWidth(48, minFactor: 0.85, maxFactor: 1.25),
                  borderRadius: 24,
                ),
                SizedBox(height: layout.itemSpacing),
                Text(
                  'Y eCard',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    fontSize: layout.scaledFontSize(28),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'بوابة البطاقات الرقمية والألعاب',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    fontSize: layout.scaledFontSize(14),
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
