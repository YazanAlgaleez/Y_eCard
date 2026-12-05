/// Centralized input validators with clear Arabic error messages.
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Validates a full name field.
  static String? fullName(String? value, {bool isArabic = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isArabic ? 'يرجى إدخال الاسم الكامل' : 'Please enter your full name';
    }
    if (trimmed.length < 2) {
      return isArabic ? 'الاسم قصير جداً' : 'Name is too short';
    }
    return null;
  }

  /// Validates an email address field.
  static String? email(String? value, {bool isArabic = true}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return isArabic
          ? 'يرجى إدخال البريد الإلكتروني'
          : 'Please enter your email address';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return isArabic
          ? 'صيغة البريد الإلكتروني غير صالحة'
          : 'Invalid email address format';
    }
    return null;
  }

  /// Validates a password field.
  static String? password(
    String? value, {
    int minLength = 6,
    bool isArabic = true,
  }) {
    if (value == null || value.isEmpty) {
      return isArabic ? 'يرجى إدخال كلمة المرور' : 'Please enter your password';
    }
    if (value.length < minLength) {
      return isArabic
          ? 'كلمة المرور يجب أن تكون $minLength أحرف على الأقل'
          : 'Password must be at least $minLength characters';
    }
    return null;
  }

  /// Validates password confirmation against [originalPassword].
  static String? confirmPassword(
    String? value,
    String originalPassword, {
    bool isArabic = true,
  }) {
    if (value == null || value.isEmpty) {
      return isArabic
          ? 'يرجى تأكيد كلمة المرور'
          : 'Please confirm your password';
    }
    if (value != originalPassword) {
      return isArabic
          ? 'كلمتا المرور غير متطابقتين'
          : 'Passwords do not match';
    }
    return null;
  }
}
