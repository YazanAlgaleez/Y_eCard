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
import '../../../store/widgets/screen_back_header.dart';
import '../../logic/cubit/auth_cubit.dart';
import '../../logic/cubit/auth_state.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';

/// Clean, responsive account registration screen matching Y eCard brand theme.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      if (!_agreedToTerms) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content:
                  Text('يرجى الموافقة على شروط الخدمة وسياسة الخصوصية للمتابعة'),
            ),
          );
        return;
      }

      context.read<AuthCubit>().registerWithEmail(
            name: _fullNameController.text,
            email: _identifierController.text,
            password: _passwordController.text,
          );
    }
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
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(
                top: layout.smallSpacing,
                bottom: layout.listBottomPadding,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ScreenBackHeader(title: 'إنشاء حساب جديد'),
                    SizedBox(height: layout.itemSpacing),

                    // Header Branding
                    Center(
                      child: StaggeredEntranceItem(
                        index: 0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppBrandLogo(
                              size: layout.scaleWidth(60,
                                  minFactor: 0.85, maxFactor: 1.2),
                              fontSize: layout.scaleWidth(32,
                                  minFactor: 0.85, maxFactor: 1.2),
                              borderRadius: 16,
                            ),
                            SizedBox(height: layout.smallSpacing),
                            Text(
                              'انضم إلى عائلة Y eCard',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: layout.scaledFontSize(20),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'أنشئ حساب تاجر جديد وابدأ بالشحن الفوري',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: textSecondaryColor,
                                fontSize: layout.scaledFontSize(13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: layout.sectionSpacing),

                    // Registration Form Card
                    StaggeredEntranceItem(
                      index: 1,
                      child: AppSurfaceCard(
                        padding: EdgeInsets.all(layout.cardPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AuthTextField(
                              controller: _fullNameController,
                              labelText: 'الاسم الكامل / اسم المتجر',
                              hintText: 'مثال: متجر النخبة للألعاب',
                              prefixIcon: Icons.badge_outlined,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              validator: AppValidators.fullName,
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
                              textInputAction: TextInputAction.next,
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

                            SizedBox(height: layout.itemSpacing),

                            AuthTextField(
                              controller: _confirmPasswordController,
                              labelText: 'تأكيد كلمة المرور',
                              prefixIcon: Icons.lock_reset_rounded,
                              obscureText: _obscureConfirmPassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) =>
                                  isLoading ? null : _handleRegister(),
                              validator: (value) =>
                                  AppValidators.confirmPassword(
                                value,
                                _passwordController.text,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Terms checkbox
                            Row(
                              children: [
                                SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: Checkbox(
                                    value: _agreedToTerms,
                                    activeColor: AppColors.primaryViolet,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    onChanged: (val) {
                                      setState(
                                          () => _agreedToTerms = val ?? true);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'أوافق على شروط الخدمة وسياسة الخصوصية لمتجر Y eCard',
                                    style: TextStyle(
                                      fontSize: layout.scaledFontSize(12.5),
                                      color: textSecondaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: layout.itemSpacing),

                            AuthPrimaryButton(
                              label: 'إنشاء الحساب',
                              isLoading: isLoading,
                              onPressed: _handleRegister,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: layout.itemSpacing),

                    // Already have an account
                    StaggeredEntranceItem(
                      index: 2,
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'لديك حساب بالفعل؟',
                              style: TextStyle(
                                fontSize: layout.scaledFontSize(14),
                                color: textSecondaryColor,
                              ),
                            ),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: Text(
                                'تسجيل الدخول',
                                style: TextStyle(
                                  fontSize: layout.scaledFontSize(14),
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryViolet,
                                ),
                              ),
                            ),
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
      },
    );
  }
}
