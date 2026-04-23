import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:journal_app/services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final isAuthenticatedProvider = StateProvider<bool>((ref) => false);

final authModeProvider = StateProvider<AuthMode>((ref) => AuthMode.none);

final pinSetupProvider = StateProvider<bool>((ref) => false);

enum AuthMode {
  none,
  biometric,
  pin,
}
