import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:adaptive_theme/adaptive_theme.dart';

final themeModeProvider = StateProvider<AdaptiveThemeMode>((ref) {
  return AdaptiveThemeMode.system;
});

final appLockEnabledProvider = StateProvider<bool>((ref) => false);

final encryptionEnabledProvider = StateProvider<bool>((ref) => false);
