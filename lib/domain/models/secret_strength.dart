// Strength classification for imported secrets.
//
// A syntactically valid secret is not necessarily a strong secret. Strength
// is always measured over decoded bytes, never over Base32 text length.
enum SecretStrengthKind { standard, weak, legacy }

class SecretStrength {
  const SecretStrength({
    required this.kind,
    required this.decodedBytes,
    required this.decodedBits,
    required this.message,
  });

  final SecretStrengthKind kind;
  final int decodedBytes;
  final int decodedBits;
  final String message;

  bool get isWeak => kind == SecretStrengthKind.weak;
  bool get isLegacy => kind == SecretStrengthKind.legacy;

  @override
  String toString() => 'SecretStrength(kind: $kind, bits: $decodedBits)';
}
