# YAOTP compatibility note

Legacy Yandex Key (`otpauth://yaotp`) is a proprietary compatibility format.
There is no stable public IETF specification, so support stays behind a
clearly named module (`YaotpEngine` + `YaotpPayload`) and is labeled
**Legacy** in the UI.

## Status of the research spike (2026-10-01)

Two candidate sources were compared:

1. **KeeYaOtp (C#, GPL-3.0)** — real implementation with unit tests.
   Used only as behavioral reference; no code copied into Authora.
   Clean-room reimplementation from the documented byte layout.
2. **Vaultwarden discussion #7302** — proposes a simpler pipeline
   (`SHA-256(PIN || fullBase32DecodedSecret)`, no CRC, no key extraction)
   with 6 illustrative vectors. Those vectors **do not reproduce** under any
   tested variant (key orders, hash/HMAC algorithms, counter encodings,
   truncation widths, base-26 directions). They are treated as unverified
   and are **not** used as acceptance vectors.

Authora implements the KeeYaOtp-compatible behavior below, verified against
its published test vectors.

## Payload layout (decoded bytes)

Raw-key exports are also supported: exactly 16 decoded bytes are treated as
the key, without checksum metadata. Enrollment requires `pin_length=4..16`
or a supplied PIN to establish its length; the PIN itself is not saved.
Other short lengths and malformed full payloads are rejected, not silently
reinterpreted as raw keys. Stored PIN length is enforced during generation.

- Minimum length 26 bytes, CRC-13 validated.
- `key` (16 bytes): `decoded[len-26 .. len-11]`.
- `userId` (8 bytes, informational only): `decoded[len-10 .. len-3]`.
- `pinLength` (4 bits) + `checksum` (12 bits): last 2 bytes.
- `pinLength = (decoded[len-2] >> 4) + 1` (range 1–16; enforced 4–16).
- `checksum = ((decoded[len-2] & 0x0F) << 8) | decoded[len-1]`,
  polynomial `0b1_1000_1111_0011`, computed over the first `len*8-12` bits.

## Pipeline

1. Base32-decode the payload (canonical RFC 4648, trailing bits zero).
2. Require length >= 26 and valid CRC; extract the 16-byte key and
   embedded pin length.
3. Require `pin.length == pinLength` (PIN is 4–16 ASCII digits).
4. `keyInput = pinUtf8 || key` (concatenation, PIN first).
5. `keyHash = SHA-256(keyInput)`.
6. If `keyHash[0] == 0x00`, strip it (31 bytes remain).
7. `counter = floor(unixSeconds / 30)` as unsigned 64-bit big-endian.
8. `mac = HMAC-SHA256(keyHash, counter)`.
9. 8-byte dynamic truncation (`offset = mac[-1] & 0x0F`), masked to 63 bits.
10. `code = base26(value % 26^8)` zero-padded to 8 lowercase `a–z`.
    Leading `a`s are significant.

- Algorithm: SHA-256 fixed. Period: 30s fixed. Both implied (absent
  from the URI).
- The original encoded blob is retained in the vault; the PIN is never
  baked into the secret at storage time.

## License review

- KeeYaOtp is GPL-3.0. Authora does not copy its code; the engine is a
  clean-room reimplementation from the documented byte layout and verified
  behavior. Do not import GPL implementation code unless Authora's licensing
  is intentionally made compatible.

## Verification (KeeYaOtp test vectors)

| PIN | secret | time (UTC) | expected |
| --- | --- | --- | --- |
| `7586` | `LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI` | 2020-02-07 08:27:00 | `oactmacq` |
| `7586` | `LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI` | 2020-02-07 15:53:30 | `wemdwrix` |
| `5210481216086702` | `JBGSAU4G7IEZG6OY4UAXX62JU4AAAAAAHTSG4HXU3M` | 2020-02-07 16:04:29 | `dfrpywob` |
| `5210481216086702` | `JBGSAU4G7IEZG6OY4UAXX62JU4AAAAAAHTSG4HXU3M` | 2020-02-07 16:30:59 | `vunyprpd` |

See `test/data/services/otp/yaotp_engine_test.dart`. Do not release YAOTP
changes until these pass on Android and iOS release builds.
