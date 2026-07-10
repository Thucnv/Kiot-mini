import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiotpro_pos/core/utils/crypto_utils.dart';

void main() {
  group('CryptoUtils Tests', () {
    test('deriveKey should produce consistent keys for the same inputs', () async {
      final key1 = await CryptoUtils.deriveKey(
        username: 'UserA',
      );
      final key2 = await CryptoUtils.deriveKey(
        username: 'usera ', // will be trimmed & lowercased
      );

      final bytes1 = await key1.extractBytes();
      final bytes2 = await key2.extractBytes();

      expect(bytes1, bytes2);
    });

    test('deriveKey should produce different keys for different inputs', () async {
      final key1 = await CryptoUtils.deriveKey(
        username: 'UserA',
      );
      final key2 = await CryptoUtils.deriveKey(
        username: 'UserB',
      );

      final bytes1 = await key1.extractBytes();
      final bytes2 = await key2.extractBytes();

      expect(bytes1, isNot(bytes2));
    });

    test('encryptData and decryptData should complete successful roundtrip', () async {
      final key = await CryptoUtils.deriveKey(
        username: 'test_user',
      );

      final originalData = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
      
      final encrypted = await CryptoUtils.encryptData(originalData, key);
      expect(encrypted, isNot(originalData));

      final decrypted = await CryptoUtils.decryptData(encrypted, key);
      expect(decrypted, originalData);
    });
  });
}
