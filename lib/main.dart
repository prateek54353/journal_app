import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:journal_app/core/theme/app_theme.dart';
import 'package:journal_app/core/router/app_router.dart';
import 'package:journal_app/core/providers/auth_provider.dart';
import 'package:journal_app/database/database_connection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  await AppDatabaseConnection.initialize();
  
  // Initialize adaptive theme
  final savedThemeMode = await AdaptiveTheme.getThemeMode();
  
  runApp(
    ProviderScope(
      child: MyApp(savedThemeMode: savedThemeMode),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  final AdaptiveThemeMode? savedThemeMode;

  const MyApp({super.key, this.savedThemeMode});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    final authService = ref.read(authServiceProvider);
    final authMode = await authService.getAuthMode();
    final hasPin = await authService.hasPin();
    
    if (authMode == AuthMode.none && !hasPin) {
      ref.read(isAuthenticatedProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    final router = AppRouter.createRouter(isAuthenticated);

    return AdaptiveTheme(
      light: AppTheme.lightTheme,
      dark: AppTheme.darkTheme,
      initial: widget.savedThemeMode ?? AdaptiveThemeMode.system,
      builder: (light, dark) => MaterialApp.router(
        title: 'Private Journal',
        theme: light,
        darkTheme: dark,
        debugShowCheckedModeBanner: false,
        routerConfig: router,
      ),
    );
  }
}
