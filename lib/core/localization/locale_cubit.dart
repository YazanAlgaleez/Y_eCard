import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/app_local_storage.dart';

/// Cubit managing the active app [Locale] (`ar` / `en`) with local persistence.
class LocaleCubit extends Cubit<Locale> {
  final AppLocalStorage? _storage;

  LocaleCubit({
    AppLocalStorage? storage,
    String initialLocaleCode = 'ar',
  })  : _storage = storage,
        super(Locale(initialLocaleCode == 'en' ? 'en' : 'ar'));

  bool get isArabic => state.languageCode == 'ar';

  Future<void> setLocale(String languageCode) async {
    final normalized = languageCode == 'en' ? 'en' : 'ar';
    if (state.languageCode == normalized) return;
    emit(Locale(normalized));
    await _storage?.saveLocaleCode(normalized);
  }

  Future<void> toggleLocale() async {
    await setLocale(isArabic ? 'en' : 'ar');
  }
}
