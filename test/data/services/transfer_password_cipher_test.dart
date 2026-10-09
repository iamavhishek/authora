import 'dart:convert';

import 'package:auth_app/data/services/transfer_password_cipher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('password requirements and inclusive length limits', () {
    for (final value in [
      'Aa1!aaa',
      'aa1!aaaa',
      'AA1!AAAA',
      'Aa!!aaaa',
      'Aa11aaaa',
      'Aa1!${'a' * 61}',
    ]) {
      expect(TransferPasswordCipher.validate(value), isNotNull);
    }
    expect(TransferPasswordCipher.validate('Aa1!aaaa'), isNull);
    expect(TransferPasswordCipher.validate('Aa1!${'a' * 60}'), isNull);
  });
  test(
    'portable encrypted export requires password and authenticates content',
    () async {
      final cipher = TransferPasswordCipher();
      const plaintext = '{"secret":"private-account-key"}';
      final encrypted = await cipher.encrypt(plaintext, 'Strong1!');
      expect(encrypted, isNot(contains('private-account-key')));
      expect(
        await TransferPasswordCipher().decrypt(encrypted, 'Strong1!'),
        plaintext,
      );
      await expectLater(
        cipher.decrypt(encrypted, 'Wrong12!'),
        throwsFormatException,
      );
      final raw = jsonDecode(encrypted) as Map<String, dynamic>;
      final bytes = base64Decode(raw['ciphertext'] as String);
      bytes[0] ^= 1;
      raw['ciphertext'] = base64Encode(bytes);
      await expectLater(
        cipher.decrypt(jsonEncode(raw), 'Strong1!'),
        throwsFormatException,
      );
      expect(await cipher.encrypt(plaintext, 'Strong1!'), isNot(encrypted));
      await expectLater(
        cipher.encrypt(plaintext, 'weak'),
        throwsFormatException,
      );
    },
  );
}
