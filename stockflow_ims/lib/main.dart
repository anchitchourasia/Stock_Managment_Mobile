import 'package:flutter/material.dart';

import 'core/auth/auth_store.dart';
import 'core/theme/app_theme.dart';
import 'features/login/login_screen.dart';
import 'features/shell/app_shell.dart';
import 'shared/widgets/stockflow_3d_cube.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.spotlightBg, AppTheme.spotlightBgDeep],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              const StockFlow3dCube(size: 108, animate: true),
              const SizedBox(height: 22),
              const Text(
                'StockFlow',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Inventory & Asset Management System',
                style: TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF93C5FD),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Image.asset(
                      'assets/images/heg logo.jpg',
                      height: 20,
                      width: 20,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'HEG Limited',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const SizedBox(
                width: 140,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: Color(0xFF1E3A6E),
                  color: AppTheme.brandAccent,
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
