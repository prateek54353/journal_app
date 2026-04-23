import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:journal_app/core/providers/auth_provider.dart';
import 'package:journal_app/services/auth_service.dart';
import 'package:go_router/go_router.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _pinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isSetupMode = false;

  @override
  void initState() {
    super.initState();
    _checkAuthSetup();
  }

  Future<void> _checkAuthSetup() async {
    final authService = ref.read(authServiceProvider);
    final hasPin = await authService.hasPin();
    final authMode = await authService.getAuthMode();
    
    setState(() {
      _isSetupMode = !hasPin && authMode == AuthMode.none;
    });
  }

  Future<void> _handleBiometricAuth() async {
    setState(() => _isLoading = true);
    
    final authService = ref.read(authServiceProvider);
    final success = await authService.authenticateWithBiometrics();
    
    if (success && mounted) {
      ref.read(isAuthenticatedProvider.notifier).state = true;
      context.go('/home');
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _handlePinAuth() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    final authService = ref.read(authServiceProvider);
    final pin = _pinController.text;
    
    if (_isSetupMode) {
      final success = await authService.setupPin(pin);
      if (success && mounted) {
        ref.read(isAuthenticatedProvider.notifier).state = true;
        context.go('/home');
      }
    } else {
      final success = await authService.verifyPin(pin);
      if (success && mounted) {
        ref.read(isAuthenticatedProvider.notifier).state = true;
        context.go('/home');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Incorrect PIN')),
        );
      }
    }
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  _isSetupMode ? 'Set up PIN' : 'Unlock Journal',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  _isSetupMode 
                      ? 'Create a 4-digit PIN to secure your journal'
                      : 'Enter your PIN or use biometric authentication',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _pinController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 32,
                      letterSpacing: 8,
                    ),
                    decoration: InputDecoration(
                      hintText: '••••',
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.length != 4) {
                        return 'Enter a 4-digit PIN';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _handlePinAuth,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isSetupMode ? 'Set PIN' : 'Unlock'),
                  ),
                ),
                if (!_isSetupMode) ...[
                  const SizedBox(height: 16),
                  Consumer(
                    builder: (context, ref, child) {
                      final authService = ref.watch(authServiceProvider);
                      return FutureBuilder<bool>(
                        future: authService.isBiometricAvailable(),
                        builder: (context, snapshot) {
                          if (snapshot.data == true) {
                            return OutlinedButton.icon(
                              onPressed: _isLoading ? null : _handleBiometricAuth,
                              icon: const Icon(Icons.fingerprint),
                              label: const Text('Use Biometrics'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }
}
