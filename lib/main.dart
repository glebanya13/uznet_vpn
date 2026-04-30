import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/vpn_provider.dart';
import 'providers/language_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/ip_geo_provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/premium_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/privacy_policy_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => VpnProvider()),
        ChangeNotifierProvider(create: (_) => IpGeoProvider()),
      ],
      child: const UzNetApp(),
    ),
  );
}

class UzNetApp extends StatelessWidget {
  const UzNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final languageProvider = context.watch<LanguageProvider>();
    return MaterialApp(
      title: 'UzNet VPN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeProvider.themeMode,
      locale: languageProvider.locale,
      supportedLocales: const [
        Locale('en'),
        Locale('ru'),
        Locale('uz'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AppNavigator(),
    );
  }
}

enum AppRoute {
  splash,
  onboarding,
  auth,
  forgotPassword,
  home,
  settings,
  profile,
  premium,
  payment,
  logs,
  privacy,
}

class AppNavigator extends StatefulWidget {
  const AppNavigator({super.key});

  @override
  State<AppNavigator> createState() => _AppNavigatorState();
}

class _AppNavigatorState extends State<AppNavigator> {
  AppRoute _current = AppRoute.splash;
  AppRoute? _previous;

  void _go(AppRoute route) {
    setState(() {
      _previous = _current;
      _current = route;
    });
  }

  void _back() {
    if (_previous != null) {
      setState(() {
        final tmp = _previous!;
        _previous = _current;
        _current = tmp;
      });
    }
  }

  Widget _buildScreen() {
    switch (_current) {
      case AppRoute.splash:
        return SplashScreen(
          onFinish: () async {
            final auth = context.read<AuthProvider>();
            await auth.init();
            if (!mounted) return;
            context.read<VpnProvider>().setAccountVpnConfig(auth.vpnConfig);
            if (auth.isLoggedIn) {
              _go(AppRoute.home);
            } else {
              _go(AppRoute.onboarding);
            }
          },
        );

      case AppRoute.onboarding:
        return OnboardingScreen(
          onFinish: () => _go(AppRoute.auth),
        );

      case AppRoute.auth:
        return AuthScreen(
          onSuccess: () => _go(AppRoute.home),
          onForgotPassword: () => _go(AppRoute.forgotPassword),
          onPrivacy: () => _go(AppRoute.privacy),
        );

      case AppRoute.forgotPassword:
        return ForgotPasswordScreen(
          onBack: () => _go(AppRoute.auth),
        );

      case AppRoute.home:
        return HomeScreen(
          onOpenProfile: () => _go(AppRoute.profile),
          onOpenSettings: () => _go(AppRoute.settings),
          onOpenLogs: () => _go(AppRoute.logs),
        );

      case AppRoute.settings:
        return SettingsScreen(
          onBack: () => _go(AppRoute.home),
          onPrivacy: () => _go(AppRoute.privacy),
          onLogs: () => _go(AppRoute.logs),
        );

      case AppRoute.profile:
        return ProfileScreen(
          onBack: () => _go(AppRoute.home),
          onPremium: () => _go(AppRoute.premium),
          onLogout: () {
            context.read<AuthProvider>().logout();
            context.read<VpnProvider>().forceDisconnect();
            _go(AppRoute.auth);
          },
        );

      case AppRoute.premium:
        return PremiumScreen(
          onBack: _back,
          onPayment: () => _go(AppRoute.payment),
        );

      case AppRoute.payment:
        return PaymentScreen(
          onBack: _back,
          onSuccess: () => _go(AppRoute.home),
        );

      case AppRoute.logs:
        return LogsScreen(
          onBack: _back,
        );

      case AppRoute.privacy:
        return PrivacyPolicyScreen(
          onBack: _back,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.fastEaseInToSlowEaseOut,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0.06, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.fastEaseInToSlowEaseOut,
        ));
        final fade = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.85, curve: Curves.easeOut),
        );
        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(_current),
        child: _buildScreen(),
      ),
    );
  }
}
