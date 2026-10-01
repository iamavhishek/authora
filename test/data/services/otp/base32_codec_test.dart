import 'dart:typed_data';

import 'package:auth_app/data/services/otp/base32_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Base32Codec', () {
    test('decodes RFC 4648 vectors', () {
      expect(Base32Codec.decode('MY======'), Uint8List.fromList([102]));
      expect(
        Base32Codec.decode('MFRA===='),
        Uint8List.fromList([97, 98]),
      );
      expect(
        String.fromCharCodes(Base32Codec.decode('JBSWY3DPEHPK3PXP')),
        'Hello!\xDE\xAD\xBE\xEF',
      );
    });

    test('accepts lowercase and whitespace', () {
      expect(
        Base32Codec.decode('jbswy3dpehpk3pxp'),
        Base32Codec.decode('JBSWY3DPEHPK3PXP'),
      );
      expect(
        Base32Codec.decode('JBSW Y3DP EHPK 3PXP'),
        Base32Codec.decode('JBSWY3DPEHPK3PXP'),
      );
    });

    test('round-trips encode/decode', () {
      final bytes = Uint8List.fromList(List.generate(20, (i) => i * 13 + 7));
      expect(Base32Codec.decode(Base32Codec.encode(bytes)), bytes);
    });

    test('rejects invalid characters', () {
      expect(() => Base32Codec.decode('NOT-BASE32!!'), throwsFormatException);
      expect(() => Base32Codec.decode('JBSWY3D*'), throwsFormatException);
    });

    test('rejects bad padding and impossible lengths', () {
      expect(() => Base32Codec.decode('MY==MY=='), throwsFormatException);
      expect(() => Base32Codec.decode('M'), throwsFormatException);
      expect(() => Base32Codec.decode('MYX'), throwsFormatException);
      expect(() => Base32Codec.decode(''), throwsFormatException);
    });

    test('rejects non-zero trailing bits', () {
      // 'MB' decodes with trailing bits set (canonical would be 'MY').
      expect(() => Base32Codec.decode('MB======'), throwsFormatException);
    });
  });
}
