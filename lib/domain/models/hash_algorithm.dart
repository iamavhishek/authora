// Hash algorithms supported for RFC 4226 / RFC 6238 credentials.
//
// Wire names are stable lowercase strings used in the v2 vault payload.
enum HashAlgorithm {
  sha1('sha1'),
  sha256('sha256'),
  sha512('sha512');

  const HashAlgorithm(this.wireName);
  final String wireName;

  static HashAlgorithm fromWireName(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final algorithm in HashAlgorithm.values) {
      if (algorithm.wireName == normalized) return algorithm;
    }
    // Accept legacy uppercase forms stored by the v1 model.
    final upper = raw.trim().toUpperCase();
    if (upper == 'SHA1') return HashAlgorithm.sha1;
    if (upper == 'SHA256') return HashAlgorithm.sha256;
    if (upper == 'SHA512') return HashAlgorithm.sha512;
    throw FormatException('Unsupported hash algorithm "$raw".');
  }

  /// HMAC output length in bytes (RFC 6238 key-length guidance).
  int get outputBytes => switch (this) {
    HashAlgorithm.sha1 => 20,
    HashAlgorithm.sha256 => 32,
    HashAlgorithm.sha512 => 64,
  };
}
