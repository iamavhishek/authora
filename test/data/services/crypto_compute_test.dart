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
      // Independently computed with Python hashlib.pbkdf2_hmac.
      expect(
        bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        '74841a3d725212217cf1693b84441204874e0c972adbec0ed29be9d756c08e35',
      );
      expect(ticks, greaterThanOrEqualTo(3));
    },
  );

  test(
    'batched encryption preserves order, distinct nonces and each row AAD',
    () async {
      final key = List.generate(32, (index) => index);
      final requests = List.generate(
        100,
        (index) => (
          plaintext: 'Account $index 🔐 नेपाली',
          aad: 'row-$index',
        ),
      );
      final boxes = await CryptoCompute.encryptBatch(requests, key);
      expect(boxes, hasLength(100));
      expect(
        boxes.map((box) => base64Encode(box.nonce)).toSet(),
        hasLength(100),
      );
      final results = await CryptoCompute.decryptBatch([
        for (var index = 0; index < boxes.length; index++)
          (box: boxes[index], aad: requests[index].aad),
      ], key);
      expect(results, requests.map((request) => request.plaintext).toList());
      expect(key, List.generate(32, (index) => index));
      await expectLater(
        CryptoCompute.decryptBatch([
          (box: boxes.first, aad: requests.first.aad),
          (box: boxes.last, aad: 'wrong-row'),
        ], key),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
      expect(await CryptoCompute.encryptBatch([], key), isEmpty);
      expect(await CryptoCompute.decryptBatch([], key), isEmpty);
    },
  );

  test(
    'worker password derivation preserves Unicode UTF-8 compatibility',
    () async {
      final bytes = await CryptoCompute.derive(
        '🔐 नेपाली',
        utf8.encode('salt'),
        4096,
      );
      expect(
        bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
        '2ed692a58ace4de40d9f68197114bdea86e25319bbb7a9670910b4ed31138d61',
      );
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
