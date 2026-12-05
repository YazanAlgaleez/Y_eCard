import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Maps authentication exceptions to clear Arabic user-facing messages.
abstract final class AuthErrorMapper {
  static String mapFirebaseAuthException(
    FirebaseAuthException e, {
    bool isArabic = true,
  }) {
    switch (e.code) {
      case 'user-not-found':
        return isArabic
            ? 'لا يوجد حساب مسجل بهذا البريد الإلكتروني.'
            : 'No account found with this email address.';
      case 'wrong-password':
        return isArabic
            ? 'كلمة المرور غير صحيحة. يرجى المحاولة مرة أخرى.'
            : 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return isArabic
            ? 'البريد الإلكتروني أو كلمة المرور غير صحيحة.'
            : 'Invalid email or password.';
      case 'email-already-in-use':
        return isArabic
            ? 'هذا البريد الإلكتروني مستخدم بالفعل. جرّب تسجيل الدخول.'
            : 'This email is already in use. Try signing in.';
      case 'invalid-email':
        return isArabic
            ? 'صيغة البريد الإلكتروني غير صالحة.'
            : 'Invalid email address format.';
      case 'weak-password':
        return isArabic
            ? 'كلمة المرور ضعيفة جداً. يرجى اختيار كلمة مرور أقوى.'
            : 'Password is too weak. Please choose a stronger one.';
      case 'user-disabled':
        return isArabic
            ? 'تم تعطيل هذا الحساب. يرجى التواصل مع الدعم الفني.'
            : 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return isArabic
            ? 'تم إجراء محاولات كثيرة جداً. يرجى الانتظار قليلاً ثم المحاولة مرة أخرى.'
            : 'Too many attempts. Please wait a moment and try again.';
      case 'operation-not-allowed':
        return isArabic
            ? 'طريقة تسجيل الدخول هذه غير مفعّلة حالياً.'
            : 'This sign-in method is currently disabled.';
      case 'network-request-failed':
        return isArabic
            ? 'تعذر الاتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'
            : 'Network error. Please check your connection and try again.';
      case 'requires-recent-login':
        return isArabic
            ? 'يتطلب هذا الإجراء إعادة تسجيل الدخول مؤخراً.'
            : 'This action requires recent authentication.';
      case 'account-exists-with-different-credential':
        return isArabic
            ? 'يوجد حساب مرتبط بهذا البريد الإلكتروني بطريقة تسجيل دخول مختلفة.'
            : 'An account already exists with this email using a different sign-in method.';
      default:
        return e.message ??
            (isArabic
                ? 'حدث خطأ غير متوقع أثناء المصادقة. يرجى المحاولة مرة أخرى.'
                : 'An unexpected authentication error occurred. Please try again.');
    }
  }

  static String mapGoogleSignInException(
    GoogleSignInException e, {
    bool isArabic = true,
  }) {
    if (e.code == GoogleSignInExceptionCode.canceled) {
      return '';
    }
    return isArabic
        ? 'تعذر تسجيل الدخول عبر Google. يرجى المحاولة مرة أخرى.'
        : 'Could not sign in with Google. Please try again.';
  }
}
