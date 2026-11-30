import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../storage/app_local_storage.dart';

/// Manages the active [ThemeMode] across the application and persists it locally.
class ThemeCubit extends Cubit<ThemeMode> {
  final AppLocalStorage? _storage;

  ThemeCubit({AppLocalStorage? storage, ThemeMode? initialMode})
      : _storage = storage,
        super(initialMode ?? storage?.getThemeMode() ?? ThemeMode.light);

  void toggleTheme() {
    final nextMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setTheme(nextMode);
  }

  void setTheme(ThemeMode mode) {
    emit(mode);
    _storage?.saveThemeMode(mode);
  }
}
