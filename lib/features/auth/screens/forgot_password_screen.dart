import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_animations.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_brand_logo.dart';
import '../../../core/widgets/responsive_page_container.dart';
import '../../store/widgets/app_surface_card.dart';
import '../../store/widgets/screen_back_header.dart';

/// Screen allowing merchants to request password reset instructions.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();

  bool _isLoading = false;
  bool _isSent = false;
  String? _submittedTarget;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  void _handleResetRequest() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      final target = _identifierController.text.trim();

      // Simulated instant dispatch
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _isSent = true;
          _submittedTarget = target;
        });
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenBackHeader(title: 'استعادة كلمة المرور'),
              SizedBox(height: layout.itemSpacing),

              // Emblem & Header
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
                        'نسيت كلمة المرور؟',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: layout.scaledFontSize(22),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'لا تقلق، أدخل بريدك الإلكتروني أو رقم هاتفك وسنرسل لك رمز الاستعادة فوراً',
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

              // Success Banner OR Input Form Card
              StaggeredEntranceItem(
                index: 1,
                child: _isSent
                    ? AppSurfaceCard(
                        padding: EdgeInsets.all(layout.cardPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(
                              child: Icon(
                                Icons.mark_email_read_rounded,
                                color: AppColors.emeraldMint,
                                size: 54,
                              ),
                            ),
                            SizedBox(height: layout.itemSpacing),
                            Text(
                              'تم إرسال تعليمات الاستعادة بنجاح!',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.emeraldMint,
                                fontWeight: FontWeight.bold,
                                fontSize: layout.scaledFontSize(16),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'أرسلنا رمز واستعادة الحساب إلى:\n$_submittedTarget',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: textSecondaryColor,
                                fontSize: layout.scaledFontSize(13),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: layout.sectionSpacing),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryViolet,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                'العودة لتسجيل الدخول',
                                style: TextStyle(
                                  fontSize: layout.scaledFontSize(14),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isSent = false;
                                  _identifierController.clear();
                                });
                              },
                              child: Text(
                                'إعادة المحاولة برقم أو بريد آخر',
                                style: TextStyle(
                                  fontSize: layout.scaledFontSize(13),
                                  color: textSecondaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Form(
                        key: _formKey,
                        child: AppSurfaceCard(
                          padding: EdgeInsets.all(layout.cardPadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'بيانات الحساب',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: layout.scaledFontSize(16),
                                ),
                              ),
                              SizedBox(height: layout.itemSpacing),

                              // Email or Phone input
                              TextFormField(
                                controller: _identifierController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _handleResetRequest(),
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
                                    return 'يرجى إدخال البريد الإلكتروني أو رقم الهاتف المسجل';
                                  }
                                  return null;
                                },
                              ),

                              SizedBox(height: layout.sectionSpacing),

                              // Submit Request Button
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
                                  onPressed: _isLoading ? null : _handleResetRequest,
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
                                          'إرسال رمز الاستعادة',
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
              ),

              SizedBox(height: layout.sectionSpacing),

              // Back to login button
              if (!_isSent)
                StaggeredEntranceItem(
                  index: 2,
                  child: Center(
                    child: TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(
                        'العودة إلى تسجيل الدخول',
                        style: TextStyle(
                          fontSize: layout.scaledFontSize(14),
                          fontWeight: FontWeight.bold,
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
    );
  }
}