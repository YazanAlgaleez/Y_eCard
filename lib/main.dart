import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/localization/locale_cubit.dart';
import 'core/storage/app_local_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/data/repositories/user_repository.dart';
import 'features/auth/logic/cubit/auth_cubit.dart';
import 'features/auth/logic/cubit/auth_state.dart';
import 'features/auth/logic/cubit/user_profile_cubit.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/printer/cubit/printer_cubit.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final localStorage = await AppLocalStorage.init();
  final authRepository = AuthRepository();
  final userRepository = UserRepository();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppLocalStorage?>.value(value: localStorage),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<UserRepository>.value(value: userRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => ThemeCubit(
              storage: localStorage,
              initialMode: localStorage.getThemeMode(),
            ),
          ),
          BlocProvider(
            create: (_) => LocaleCubit(
              storage: localStorage,
              initialLocaleCode: localStorage.getLocaleCode(),
            ),
          ),
          BlocProvider(
            create: (_) => PrinterCubit(storage: localStorage),
          ),
          BlocProvider(
            create: (_) => AuthCubit(authRepository: authRepository),
          ),
          BlocProvider(
            create: (_) {
              final cubit = UserProfileCubit(userRepository: userRepository);
              final currentUser = authRepository.currentUser;
              if (currentUser != null) {
                cubit.watchUser(currentUser.uid);
              }
              return cubit;
            },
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
    AuthCubit? authCubit;
    try {
      authCubit = context.read<AuthCubit>();
    } catch (_) {}

    LocaleCubit? localeCubit;
    try {
      localeCubit = context.read<LocaleCubit>();
    } catch (_) {}

    Widget buildMaterialApp(ThemeMode themeMode, Locale locale) {
      return MaterialApp(
        showPerformanceOverlay: false,
        debugShowCheckedModeBanner: false,
        title: 'Y eCard',
        locale: locale,
        supportedLocales: const [
          Locale('ar'),
          Locale('en'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: themeMode,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeAnimationDuration: const Duration(milliseconds: 250),
        themeAnimationCurve: Curves.easeOutCubic,
        builder: (context, child) => Directionality(
          textDirection: locale.languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        ),
        home: home ?? const SplashScreen(),
      );
    }

    Widget app = BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        if (localeCubit != null) {
          return BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) => buildMaterialApp(themeMode, locale),
          );
        }
        return buildMaterialApp(themeMode, const Locale('ar'));
      },
    );

    if (authCubit != null) {
      app = BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.read<UserProfileCubit>().watchUser(state.user.uid);
          } else if (state is AuthUnauthenticated) {
            context.read<UserProfileCubit>().clear();
            
          }
        },
        child: app,
      );
    }

    return app;
  }
}