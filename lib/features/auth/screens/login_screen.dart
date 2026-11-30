import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_brand_logo.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../store/screens/home_screen.dart';
import '../../store/widgets/app_surface_card.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Clean, responsive authentication UI designed for light and dark themes.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _rememberMe = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      // Smooth simulated entrance into the home store
      Future<void>.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() => _isLoading = false);
        Navigator.of(context).pushReplacement(
          SmoothPageRoute<void>(page: const HomeScreen()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final layout = ResponsiveLayout.of(context);

    final textSecondaryColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      body: ResponsivePageContainer(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: layout.sectionSpacing),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header: Emblem & Greeting
                  Center(
                    child: StaggeredEntranceItem(
                      index: 0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppBrandLogo(
                            size: layout.scaleWidth(72, minFactor: 0.85, maxFactor: 1.2),
                            fontSize: layout.scaleWidth(38, minFactor: 0.85, maxFactor: 1.2),
                            borderRadius: 20,
                          ),
                          SizedBox(height: layout.itemSpacing),
                          Text(
                            'Y eCard',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: layout.scaledFontSize(24),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'مرحباً بك مجدداً في بوابة البطاقات الرقمية',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textSecondaryColor,
                              fontSize: layout.scaledFontSize(14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: layout.sectionSpacing),

                  // Login Form Card
                  StaggeredEntranceItem(
                    index: 1,
                    child: AppSurfaceCard(
                      padding: EdgeInsets.all(layout.cardPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'تسجيل الدخول',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: layout.scaledFontSize(16),
                            ),
                          ),
                          SizedBox(height: layout.itemSpacing),

                          // Identifier Field (Email / Phone / Username)
                          TextFormField(
                            controller: _identifierController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'البريد الإلكتروني أو رقم الهاتف',
                              hintText: 'user@example.com أو 079xxxxxxx',
                              prefixIcon: const Icon(Icons.person_outline_rounded),
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.darkElevatedSurface
                                  : AppColors.lightElevatedSurface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryViolet,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'يرجى إدخال البريد الإلكتروني أو رقم الهاتف';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: layout.itemSpacing),

                          // Password Field
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _handleLogin(),
                            decoration: InputDecoration(
                              labelText: 'كلمة المرور',
                              hintText: '••••••••',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                                onPressed: () {
                                  setState(() => _obscurePassword = !_obscurePassword);
                                },
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.darkElevatedSurface
                                  : AppColors.lightElevatedSurface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryViolet,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'يرجى إدخال كلمة المرور';
                              }
                              if (value.length < 6) {
                                return 'كلمة المرور يجب أن لا تقل عن 6 خانات';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: layout.smallSpacing),

                          // Remember me and Forgot password
                          Row(
                            children: [
                              Transform.scale(
                                scale: 0.9,
                                child: Checkbox(
                                  value: _rememberMe,
                                  activeColor: AppColors.primaryViolet,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  onChanged: (val) {
                                    setState(() => _rememberMe = val ?? true);
                                  },
                                ),
                              ),
                              Text(
                                'تذكرني',
                                style: TextStyle(
                                  fontSize: layout.scaledFontSize(13),
                                  color: textSecondaryColor,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    SmoothPageRoute<void>(
                                      page: const ForgotPasswordScreen(),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                ),
                                child: Text(
                                  'نسيت كلمة المرور؟',
                                  style: TextStyle(
                                    fontSize: layout.scaledFontSize(13),
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryViolet,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: layout.itemSpacing),

                          // Submit Button
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: layout.minTouchTarget,
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryViolet,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: _isLoading ? null : _handleLogin,
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'دخول الحساب',
                                      style: TextStyle(
                                        fontSize: layout.scaledFontSize(15),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: layout.sectionSpacing),

                  // Bottom Secondary Actions
                  StaggeredEntranceItem(
                    index: 2,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'ليس لديك حساب تاجر؟',
                            style: TextStyle(
                              fontSize: layout.scaledFontSize(14),
                              color: textSecondaryColor,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                SmoothPageRoute<void>(
                                  page: const RegisterScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'إنشاء حساب جديد',
                              style: TextStyle(
                                fontSize: layout.scaledFontSize(14),
                                fontWeight: FontWeight.bold,
                                color: AppColors.emeraldMint,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Guest / Quick browse action
                  StaggeredEntranceItem(
                    index: 3,
                    child: Center(
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            SmoothPageRoute<void>(page: const HomeScreen()),
                          );
                        },
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          size: 16,
                          color: AppColors.primaryViolet,
                        ),
                        label: Text(
                          'تصفح كزائر / متجر تجريبي',
                          style: TextStyle(
                            fontSize: layout.scaledFontSize(13),
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryViolet,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}