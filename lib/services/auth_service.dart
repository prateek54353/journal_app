import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:journal_app/core/providers/auth_provider.dart';

class AuthService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _pinKey = 'app_pin';
  static const String _authModeKey = 'auth_mode';

  Future<bool> isBiometricAvailable() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return isAvailable && isDeviceSupported;
    } catch (e) {
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access your journal',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } on PlatformException catch (e) {
      return false;
    }
  }

  Future<bool> setupPin(String pin) async {
    if (pin.length < 4) return false;
    await _secureStorage.write(key: _pinKey, value: pin);
    await _secureStorage.write(key: _authModeKey, value: AuthMode.pin.name);
    return true;
  }

  Future<bool> verifyPin(String pin) async {
    final storedPin = await _secureStorage.read(key: _pinKey);
    return storedPin == pin;
  }

  Future<bool> hasPin() async {
    final pin = await _secureStorage.read(key: _pinKey);
    return pin != null && pin.isNotEmpty;
  }

  Future<AuthMode> getAuthMode() async {
    final mode = await _secureStorage.read(key: _authModeKey);
    if (mode == null) return AuthMode.none;
    return AuthMode.values.firstWhere(
      (e) => e.name == mode,
      orElse: () => AuthMode.none,
    );
  }

  Future<void> setAuthMode(AuthMode mode) async {
    await _secureStorage.write(key: _authModeKey, value: mode.name);
  }

  Future<void> clearAuth() async {
    await _secureStorage.delete(key: _pinKey);
    await _secureStorage.delete(key: _authModeKey);
  }

  Future<void> disableBiometric() async {
    await setAuthMode(AuthMode.none);
  }
}
