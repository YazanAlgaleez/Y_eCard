import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_animations.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_brand_logo.dart';
import '../../../../core/widgets/responsive_page_container.dart';
import '../../../store/screens/home_screen.dart';
import '../../../store/widgets/app_surface_card.dart';
import '../../logic/cubit/auth_cubit.dart';
import '../../logic/cubit/auth_state.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_sign_in_button.dart';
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
      context.read<AuthCubit>().signInWithEmail(
            email: _identifierController.text,
            password: _passwordController.text,
          );
    }
  }

  void _handleGoogleSignIn() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().signInWithGoogle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final layout = ResponsiveLayout.of(context);

    final textSecondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            SmoothPageRoute<void>(page: const HomeScreen()),
            (route) => false,
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: theme.colorScheme.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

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
                                size: layout.scaleWidth(72,
                                    minFactor: 0.85, maxFactor: 1.2),
                                fontSize: layout.scaleWidth(38,
                                    minFactor: 0.85, maxFactor: 1.2),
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

                              AuthTextField(
                                controller: _identifierController,
                                labelText: 'البريد الإلكتروني',
                                hintText: 'user@example.com',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                validator: AppValidators.email,
                              ),

                              SizedBox(height: layout.itemSpacing),

                              AuthTextField(
                                controller: _passwordController,
                                labelText: 'كلمة المرور',
                                prefixIcon: Icons.lock_outline_rounded,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) =>
                                    isLoading ? null : _handleLogin(),
                                validator: AppValidators.password,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Remember Me & Forgot Password
                              Row(
                                children: [
                                  SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      activeColor: AppColors.primaryViolet,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      onChanged: (val) {
                                        setState(
                                            () => _rememberMe = val ?? true);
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
                                    onPressed: isLoading
                                        ? null
                                        : () {
                                            Navigator.of(context).push(
                                              SmoothPageRoute<void>(
                                                page:
                                                    const ForgotPasswordScreen(),
                                              ),
                                            );
                                          },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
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

                              AuthPrimaryButton(
                                label: 'دخول الحساب',
                                isLoading: isLoading,
                                onPressed: _handleLogin,
                              ),

                              SizedBox(height: layout.itemSpacing * 0.75),

                              GoogleSignInButton(
                                isLoading: isLoading,
                                onPressed: _handleGoogleSignIn,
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
                                onPressed: isLoading
                                    ? null
                                    : () {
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
                            onPressed: isLoading
                                ? null
                                : () {
                                    Navigator.of(context).pushReplacement(
                                      SmoothPageRoute<void>(
                                          page: const HomeScreen()),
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
      },
    );
  }
}
