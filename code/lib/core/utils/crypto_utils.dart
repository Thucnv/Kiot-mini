import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

class CryptoUtils {
  static const String _defaultSalt = "kiotpro_pos_fixed_salt_v1";

  /// Derives a 256-bit SecretKey from username and an optional salt.
  static Future<SecretKey> deriveKey({
    required String username,
    String? salt,
  }) async {
    final normalizedUser = username.trim().toLowerCase();
    final passwordSource = normalizedUser;
    final List<int> saltBytes = utf8.encode(salt ?? _defaultSalt);

    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 10000,
      bits: 256,
    );

    return await pbkdf2.deriveKeyFromPassword(
      password: passwordSource,
      nonce: saltBytes,
    );
  }

  /// Encrypts bytes using AES-GCM (256-bit) and returns concatenated bytes (nonce + cipherText + mac).
  static Future<Uint8List> encryptData(Uint8List data, SecretKey secretKey) async {
    final algorithm = AesGcm.with256bits();
    final secretBox = await algorithm.encrypt(
      data,
      secretKey: secretKey,
    );
    final concatenated = secretBox.concatenation();
    return Uint8List.fromList(concatenated);
  }

  /// Decrypts bytes using AES-GCM (256-bit) from concatenated bytes (nonce + cipherText + mac).
  static Future<Uint8List> decryptData(Uint8List encryptedData, SecretKey secretKey) async {
    final algorithm = AesGcm.with256bits();
    final secretBox = SecretBox.fromConcatenation(
      encryptedData,
      nonceLength: 12,
      macLength: 16,
    );
    final decryptedBytes = await algorithm.decrypt(
      secretBox,
      secretKey: secretKey,
    );
    return Uint8List.fromList(decryptedBytes);
  }
}
