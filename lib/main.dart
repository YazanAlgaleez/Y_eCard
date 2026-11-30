import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/storage/app_local_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/printer/cubit/printer_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localStorage = await AppLocalStorage.init();

  runApp(
    RepositoryProvider<AppLocalStorage?>.value(
      value: localStorage,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(
              storage: localStorage,
              initialMode: localStorage.getThemeMode(),
            ),
          ),
          BlocProvider(
            create: (_) => PrinterCubit(storage: localStorage),
          ),
        ],
        child: const TopUpStoreApp(),
      ),
    ),
  );
}

/// Root widget configuring global theme state and right-to-left directionality.
class TopUpStoreApp extends StatelessWidget {
  final Widget? home;

  const TopUpStoreApp({
    super.key,
    this.home,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          showPerformanceOverlay: false,
          debugShowCheckedModeBanner: false,
          title: 'Y eCard',
          themeMode: themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeAnimationDuration: const Duration(milliseconds: 250),
          themeAnimationCurve: Curves.easeOutCubic,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: home ?? const SplashScreen(),
        );
      },
    );
  }
}