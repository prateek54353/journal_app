import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class EncryptionService {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _encryptionKeyKey = 'encryption_key';

  Future<Key> getOrCreateEncryptionKey() async {
    String? existingKey = await _secureStorage.read(key: _encryptionKeyKey);
    
    if (existingKey == null) {
      final key = Key.fromSecureRandom(32);
      await _secureStorage.write(key: _encryptionKeyKey, value: key.base64);
      return key;
    }
    
    return Key.fromBase64(existingKey);
  }

  Future<IV> generateIV() async {
    return IV.fromSecureRandom(16);
  }

  Future<String> encrypt(String plaintext) async {
    final key = await getOrCreateEncryptionKey();
    final iv = await generateIV();
    final encrypter = Encrypter(AES(key));
    
    final encrypted = encrypter.encrypt(plaintext, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  Future<String> decrypt(String ciphertext) async {
    final key = await getOrCreateEncryptionKey();
    final parts = ciphertext.split(':');
    
    if (parts.length != 2) throw Exception('Invalid ciphertext format');
    
    final iv = IV.fromBase64(parts[0]);
    final encrypted = Encrypted.fromBase64(parts[1]);
    final encrypter = Encrypter(AES(key));
    
    return encrypter.decrypt(encrypted, iv: iv);
  }

  Future<void> clearEncryptionKey() async {
    await _secureStorage.delete(key: _encryptionKeyKey);
  }
}
