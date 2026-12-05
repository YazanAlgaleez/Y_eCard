import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_animations.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_brand_logo.dart';
import '../../../../core/widgets/responsive_page_container.dart';
import '../../../store/widgets/app_surface_card.dart';
import '../../../store/widgets/screen_back_header.dart';
import '../../logic/cubit/auth_cubit.dart';
import '../../logic/cubit/auth_state.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_text_field.dart';

/// Screen allowing merchants to request password reset instructions.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();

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
      context.read<AuthCubit>().sendPasswordReset(
            email: _identifierController.text,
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
        if (state is AuthPasswordResetSent) {
          setState(() {
            _isSent = true;
            _submittedTarget = state.email;
          });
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
                            size: layout.scaleWidth(64,
                                minFactor: 0.85, maxFactor: 1.2),
                            fontSize: layout.scaleWidth(34,
                                minFactor: 0.85, maxFactor: 1.2),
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
                            'لا تقلق، أدخل بريدك الإلكتروني وسنرسل لك رابط الاستعادة فوراً',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textSecondaryColor,
                              fontSize: layout.scaledFontSize(13.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: layout.sectionSpacing),

                  // Main Card
                  StaggeredEntranceItem(
                    index: 1,
                    child: AppSurfaceCard(
                      padding: EdgeInsets.all(layout.cardPadding),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isSent
                            ? Column(
                                key: const ValueKey('sent_state'),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Icon(
                                    Icons.mark_email_read_rounded,
                                    size: 56,
                                    color: AppColors.emeraldMint,
                                  ),
                                  SizedBox(height: layout.itemSpacing),
                                  Text(
                                    'تم إرسال رابط الاستعادة بنجاح',
                                    textAlign: TextAlign.center,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: layout.scaledFontSize(16),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'تحقق من $_submittedTarget واتبع التعليمات لتعيين كلمة مرور جديدة لحسابك.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: textSecondaryColor,
                                      fontSize: layout.scaledFontSize(13),
                                    ),
                                  ),
                                  SizedBox(height: layout.sectionSpacing),
                                  AuthPrimaryButton(
                                    label: 'العودة لتسجيل الدخول',
                                    isLoading: false,
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                  ),
                                ],
                              )
                            : Form(
                                key: _formKey,
                                child: Column(
                                  key: const ValueKey('form_state'),
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    AuthTextField(
                                      controller: _identifierController,
                                      labelText: 'البريد الإلكتروني',
                                      hintText: 'user@example.com',
                                      prefixIcon: Icons.email_outlined,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => isLoading
                                          ? null
                                          : _handleResetRequest(),
                                      validator: AppValidators.email,
                                    ),
                                    SizedBox(height: layout.itemSpacing),
                                    AuthPrimaryButton(
                                      label: 'إرسال رابط الاستعادة',
                                      isLoading: isLoading,
                                      onPressed: _handleResetRequest,
                                    ),
                                  ],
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
      },
    );
  }
}
