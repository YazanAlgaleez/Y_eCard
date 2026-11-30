import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_brand_logo.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../store/screens/home_screen.dart';
import '../../store/widgets/app_surface_card.dart';
import '../../store/widgets/screen_back_header.dart';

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
  bool _isLoading = false;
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
              content: Text('يرجى الموافقة على شروط الخدمة وسياسة الخصوصية للمتابعة'),
            ),
          );
        return;
      }

      setState(() => _isLoading = true);

      // Smooth simulated entrance into home store
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() => _isLoading = false);
        Navigator.of(context).pushAndRemoveUntil(
          SmoothPageRoute<void>(page: const HomeScreen()),
          (route) => false,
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
                          size: layout.scaleWidth(64, minFactor: 0.85, maxFactor: 1.2),
                          fontSize: layout.scaleWidth(34, minFactor: 0.85, maxFactor: 1.2),
                          borderRadius: 18,
                        ),
                        SizedBox(height: layout.itemSpacing),
                        Text(
                          'انضم إلى تجار Y eCard',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: layout.scaledFontSize(22),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'سجّل حسابك الآن واستفد من أسعار الجملة والطباعة الفورية',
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

                SizedBox(height: layout.itemSpacing),

                // Form Card
                StaggeredEntranceItem(
                  index: 1,
                  child: AppSurfaceCard(
                    padding: EdgeInsets.all(layout.cardPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Full name or merchant name
                        TextFormField(
                          controller: _fullNameController,
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'الاسم الكامل أو اسم المتجر',
                            hintText: 'مثال: يزن القليص',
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
                              return 'يرجى إدخال الاسم الكامل أو اسم المتجر';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: layout.itemSpacing),

                        // Identifier (Email / Phone)
                        TextFormField(
                          controller: _identifierController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'البريد الإلكتروني أو رقم الهاتف',
                            hintText: 'user@example.com أو 079xxxxxxx',
                            prefixIcon: const Icon(Icons.alternate_email_rounded),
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

                        // Password
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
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

                        SizedBox(height: layout.itemSpacing),

                        // Confirm Password
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _handleRegister(),
                          decoration: InputDecoration(
                            labelText: 'تأكيد كلمة المرور',
                            hintText: '••••••••',
                            prefixIcon: const Icon(Icons.shield_outlined),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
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
                              return 'يرجى تأكيد كلمة المرور';
                            }
                            if (value != _passwordController.text) {
                              return 'كلمتا المرور غير متطابقتين';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: layout.smallSpacing),

                        // Terms and Conditions checkbox
                        Row(
                          children: [
                            Transform.scale(
                              scale: 0.9,
                              child: Checkbox(
                                value: _agreedToTerms,
                                activeColor: AppColors.primaryViolet,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                onChanged: (val) {
                                  setState(() => _agreedToTerms = val ?? true);
                                },
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'أوافق على شروط الخدمة وسياسة الخصوصية',
                                style: TextStyle(
                                  fontSize: layout.scaledFontSize(12),
                                  color: textSecondaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: layout.itemSpacing),

                        // Register Submit Button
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
                            onPressed: _isLoading ? null : _handleRegister,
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
                                    'إنشاء الحساب',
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

                // Back to Login link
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
                          onPressed: () => Navigator.of(context).pop(),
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
  }
}