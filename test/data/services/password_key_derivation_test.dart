import 'dart:convert';

import 'package:auth_app/data/services/password_key_derivation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Independently calculated PBKDF2-HMAC-SHA256 vectors, including the
  // existing Android vault format and the app PIN verifier's round count.
  final vectors = [
    (
      password: 'Vault123!',
      iterations: 1000,
      expected: 'XKSHv+uU5cY+kT5fFvlJ89JNbmF0UJIFWlnrZWMhRp4=',
    ),
    (
      password: 'Vaulté123!🔐',
      iterations: 1000,
      expected: 'Kw4aBIWXKtRH3523ddtF+Rq341Bx5rzaO7XyEP+9xaQ=',
    ),
    (
      password: '174829',
      iterations: 100000,
      expected: 'ZNLRtEVk8IqckGJ9gfsjyOm3ypzrbeUVyK8tgBBbEhM=',
    ),
  ];
  for (var index = 0; index < vectors.length; index++) {
    final vector = vectors[index];
    test('package derivation matches compatibility vector $index', () async {
      final key = await PasswordKeyDerivation.derive(
        vector.password,
        List<int>.generate(16, (i) => i),
        vector.iterations,
      );
      try {
        expect(base64Encode(await key.extractBytes()), vector.expected);
      } finally {
        key.destroy();
      }
    });
  }
}
