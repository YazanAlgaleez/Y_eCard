import 'package:flutter/widgets.dart';

import '../../../core/localization/app_strings.dart';

/// Translates catalog categories, product titles, badges, and region notes.
abstract final class StoreLocalization {
  static const Map<String, String> _categoriesEn = {
    'الكل': 'All',
    'ألعاب': 'Games',
    'بطاقات رقمية': 'Digital Cards',
    'شحن ID': 'Direct ID',
    'أكواد': 'Codes',
  };

  static const Map<String, String> _titlesEn = {
    'ببجي موبايل': 'PUBG Mobile',
    'فري فاير': 'Free Fire',
    'جواكر': 'Jawaker',
    'جوجل بلاي': 'Google Play',
    'آيتونز': 'iTunes',
    'أبل ستور': 'Apple Store',
    'بلايستيشن': 'PlayStation',
    'إكس بوكس': 'Xbox',
    'نتفليكس': 'Netflix',
    'ستيم': 'Steam',
    'فورتنايت': 'Fortnite',
    'روبلوكس': 'Roblox',
    'تيك توك': 'TikTok',
    'لايكي': 'Likee',
    'سبوتيفاي': 'Spotify',
    'شاهد': 'Shahid',
  };

  static const Map<String, String> _badgesEn = {
    'ID / كود': 'ID / Code',
    'كود فوري': 'Instant Code',
    'شحن مباشر': 'Direct Top-Up',
    'اشتراك': 'Subscription',
  };

  static const Map<String, String> _regionsEn = {
    'أمريكي / إماراتي': 'US / UAE',
    'سعودي / أمريكي': 'KSA / US',
    'عالمي': 'Global',
    'عالمي / GL': 'Global / GL',
    'أمريكي US': 'US',
    'إماراتي UAE': 'UAE',
    'سعودي KSA': 'KSA',
  };

  static String category(BuildContext context, String value) {
    if (context.isArabic) return value;
    return _categoriesEn[value] ?? value;
  }

  static String productTitle(BuildContext context, String value) {
    if (context.isArabic) return value;
    return _titlesEn[value] ?? value;
  }

  static String badge(BuildContext context, String value) {
    if (context.isArabic) return value;
    return _badgesEn[value] ?? value;
  }

  static String regionNote(BuildContext context, String value) {
    if (context.isArabic) return value;
    return _regionsEn[value] ?? value;
  }
}
