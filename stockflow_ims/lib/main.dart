import 'dart:io';

import 'package:flutter/material.dart';

import 'core/auth/auth_store.dart';
import 'core/theme/app_theme.dart';
import 'features/login/login_screen.dart';
import 'features/shell/app_shell.dart';
import 'shared/widgets/clay_card.dart';
import 'shared/widgets/stockflow_3d_cube.dart';

/// Allows self-signed or expired HTTPS certificates for HEG's internal and
/// external gateway hosts (matching the reference HEG app configuration).
class _HegHttpOverrides extends HttpOverrides {
  static const Set<String> _trustedHosts = {
    '103.85.92.70',
    '192.168.9.228',
  };

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) =>
              _trustedHosts.contains(host);
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = _HegHttpOverrides();
  runApp(const StockFlowApp());
}

/// Root widget bootstrapping [ThemeStore] and [AuthStore] before routing.
class StockFlowApp extends StatefulWidget {
  const StockFlowApp({super.key});

  @override
  State<StockFlowApp> createState() => _StockFlowAppState();
}

class _StockFlowAppState extends State<StockFlowApp> {
  final AuthStore _authStore = AuthStore();
  final ThemeStore _themeStore = ThemeStore();

  @override
  void initState() {
    super.initState();
    _authStore.init();
    _themeStore.init();
  }

  @override
  void dispose() {
    _authStore.dispose();
    _themeStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_authStore, _themeStore]),
      builder: (context, _) {
        return MaterialApp(
          title: 'StockFlow IMS',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.light(),
          themeMode: ThemeMode.light,
          builder: (context, child) => ClayBackground(
            child: child ?? const SizedBox.shrink(),
          ),
          home: !_authStore.isInitialized
              ? const _SplashScreen()
              : _authStore.isAuthenticated
                  ? AppShell(
                      authStore: _authStore,
                      themeStore: _themeStore,
                    )
                  : LoginScreen(
                      authStore: _authStore,
                      themeStore: _themeStore,
                    ),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ClayBackground(
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              ClayCard(
                borderRadius: 36,
                padding: const EdgeInsets.all(22),
                depth: 1.2,
                child: const StockFlow3dCube(size: 88, animate: true),
              ),
              const SizedBox(height: 24),
              const Text(
                'StockFlow',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: ClayPalette.inkPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Inventory & Asset Management System',
                style: TextStyle(
                  fontSize: 13.5,
                  color: ClayPalette.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      'assets/images/heg logo.jpg',
                      height: 22,
                      width: 22,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'HEG Limited',
                    style: TextStyle(
                      color: ClayPalette.inkSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 150,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: const LinearProgressIndicator(
                    minHeight: 5,
                    backgroundColor: ClayPalette.indigoSoft,
                    color: ClayPalette.indigo,
                  ),
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}
