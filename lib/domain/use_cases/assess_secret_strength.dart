import 'package:auth_app/data/services/otp/base32_codec.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/domain/models/secret_strength.dart';

/// Strength assessment over decoded bytes (never Base32 text length).
class AssessSecretStrength {
  const AssessSecretStrength();

  SecretStrength call({
    required String base32Secret,
    required HashAlgorithm algorithm,
  }) {
    final bytes = Base32Codec.decode(base32Secret);
    try {
      final bits = bytes.length * 8;
      if (bytes.length < 16) {
        return SecretStrength(
          kind: SecretStrengthKind.weak,
          decodedBytes: bytes.length,
          decodedBits: bits,
          message:
              'This key decodes to $bits bits. '
              'RFC 4226 requires at least 128 bits and recommends 160 bits.',
        );
      }
      final expected = algorithm.outputBytes;
      if (bytes.length < expected) {
        return SecretStrength(
          kind: SecretStrengthKind.weak,
          decodedBytes: bytes.length,
          decodedBits: bits,
          message:
              'This key decodes to $bits bits, below the ${expected * 8}-bit '
              'length preferred for ${algorithm.wireName.toUpperCase()} interoperability.',
        );
      }
      return SecretStrength(
        kind: SecretStrengthKind.standard,
        decodedBytes: bytes.length,
        decodedBits: bits,
        message: 'Standard strength key ($bits bits).',
      );
    } finally {
      bytes.fillRange(0, bytes.length, 0);
    }
  }

  static SecretStrength legacy(String message) => SecretStrength(
    kind: SecretStrengthKind.legacy,
    decodedBytes: 0,
    decodedBits: 0,
    message: message,
  );
}
