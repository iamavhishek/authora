import 'dart:async';
import 'dart:convert';

import 'package:auth_app/data/services/crypto_compute.dart';
import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    '600000-round password derivation leaves the caller responsive',
    () async {
      var ticks = 0;
      final timer = Timer.periodic(
        const Duration(milliseconds: 10),
        (_) => ticks++,
      );
      addTearDown(timer.cancel);
      final bytes = await CryptoCompute.derive(
        'Vault123!',
        List.generate(16, (i) => i),
        600000,
      );
      timer.cancel();
      expect(bytes, hasLength(32));
      expect(ticks, greaterThanOrEqualTo(3));
    },
  );

  test(
    'large Unicode vault interoperates with existing AES-GCM payloads',
    () async {
      final key = List.generate(32, (i) => i);
      final plaintext = List.filled(16000, 'Account 🔐 नेपाली\n').join();
      const aad = 'vault-id:false';
      final legacy = await DartAesGcm.with256bits().encrypt(
        utf8.encode(plaintext),
        secretKey: SecretKey(key),
        aad: utf8.encode(aad),
      );
      expect(await CryptoCompute.decrypt(legacy, key, aad), plaintext);
      final encrypted = await CryptoCompute.encrypt(plaintext, key, aad);
      final decrypted = await DartAesGcm.with256bits().decrypt(
        encrypted,
        secretKey: SecretKey(key),
        aad: utf8.encode(aad),
      );
      expect(utf8.decode(decrypted), plaintext);
      expect(key, List.generate(32, (i) => i));
      await expectLater(
        CryptoCompute.decrypt(encrypted, key, 'wrong-aad'),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    },
  );
}
