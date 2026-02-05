import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'repositories/firestore_repository.dart';
import 'services/auth_service.dart';
import 'services/firebase_bootstrap.dart';
import 'services/notification_service.dart';
import 'state/app_state.dart';
import 'ui/screens/admin_screens.dart';
import 'ui/screens/auth_screen.dart';
import 'ui/screens/booking_screen.dart';
import 'ui/screens/dashboard_screen.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/services_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  await NotificationService().initialize();

  final authService = AuthService(FirebaseAuth.instance);
  final repo = FirestoreRepository(FirebaseFirestore.instance);

  runApp(
    MultiProvider(
      providers: [
        Provider<FirestoreRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => AppState(authService, repo)),
      ],
      child: const SantiagoApp(),
    ),
  );
}

class SantiagoApp extends StatelessWidget {
  const SantiagoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final userTheme = state.appUser?.themeMode;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: "Santiago's Barbershop",
      themeMode: switch (userTheme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20), brightness: Brightness.light),
        useMaterial3: true,
        textTheme: Theme.of(context).textTheme.apply(fontSizeFactor: 1.22),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF90CAF9), brightness: Brightness.dark),
        useMaterial3: true,
        textTheme: Theme.of(context).textTheme.apply(fontSizeFactor: 1.22),
      ),
      routerConfig: _router(state),
    );
  }

  GoRouter _router(AppState state) {
    return GoRouter(
      initialLocation: '/auth',
      refreshListenable: state,
      redirect: (_, s) {
        final isAuth = state.isLoggedIn;
        final onboarded = state.appUser != null;
        if (!isAuth) return '/auth';
        if (!onboarded && s.fullPath != '/onboarding') return '/onboarding';
        if (onboarded && (s.fullPath == '/auth' || s.fullPath == '/onboarding')) return '/dashboard';
        return null;
      },
      routes: [
        GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
        GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
        GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
        GoRoute(path: '/services', builder: (_, __) => const ServicesScreen()),
        GoRoute(path: '/booking', builder: (_, __) => const BookingScreen()),
        GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        GoRoute(path: '/admin/operativo', builder: (_, __) => const AdminOperativoScreen()),
        GoRoute(path: '/admin/tecnico', builder: (_, __) => const AdminTecnicoScreen()),
      ],
    );
  }
}
