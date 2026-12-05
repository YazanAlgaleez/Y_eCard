import 'package:flutter/widgets.dart';

/// Lightweight bilingual helper for Arabic (`ar`) and English (`en`).
extension AppStringsContext on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  String tr(String ar, String en) => isArabic ? ar : en;
}
