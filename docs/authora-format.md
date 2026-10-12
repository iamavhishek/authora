# Authora encrypted export, version 1

Authora uses the `.authora` extension and continues importing legacy `.tokn`
files. Version 1 retains the `tokn-encrypted` and `tokn-backup` wire identifiers
for compatibility; encryption and key derivation are unchanged.

The `.authora` file is a UTF-8 JSON encryption envelope. An importing app must
implement this format; the extension alone does not imply compatibility.
Exports use the vault password created during onboarding. The destination may
use a different local vault password after decrypting and importing the file.

## Encryption envelope

| Field | Value |
| --- | --- |
| `format` | `tokn-encrypted` |
| `version` | Integer `1` |
| `kdf` | `PBKDF2-HMAC-SHA256` |
| `iterations` | Integer `600000` |
| `cipher` | `AES-256-GCM` |
| `salt` | Base64-encoded random 16 bytes |
| `nonce` | Base64-encoded random 12 bytes |
| `ciphertext` | Base64-encoded encrypted payload, without the authentication tag |
| `mac` | Base64-encoded 16-byte GCM authentication tag |

Derive a 32-byte AES key using PBKDF2-HMAC-SHA256 with 600,000 iterations,
UTF-8 password bytes, and the decoded salt. Passwords are used exactly as entered:
do not trim or normalize them. Newly created passwords have 8–64 Unicode code
points, at least one ASCII uppercase letter, lowercase letter, digit, and one
non-alphanumeric, non-whitespace character.

Decrypt using AES-256-GCM with the derived key, nonce, ciphertext, and tag.
Additional authenticated data is empty. Reject a failed authentication tag;
do not expose or import any unauthenticated plaintext. Random salt and nonce
are regenerated on each export.

## Decrypted payload

The plaintext is UTF-8 Authora JSON backup version 1:

```json
{
  "format": "tokn-backup",
  "version": 1,
  "tags": [],
  "accounts": []
}
```

Accounts use the version 2 `AuthenticatorAccount` schema implemented in
`lib/domain/models/authenticator_account.dart`, with canonical configurations
from `lib/domain/models/authenticator_config.dart`. Export retains account keys,
issuer, label, creation date, notes, tags, icon, algorithm parameters, and HOTP
counters. Deleted accounts and stored PINs are excluded. Imported mOTP accounts
always ask for their PIN. Validate the complete payload with
`AccountTransferCodec` before displaying an import preview or writing accounts.

Authora accepts import files up to 5 MiB and backups up to 1,000 accounts. Do not
log passwords, decrypted payloads, account keys, or parser errors containing
untrusted input. The password is not stored in the export; loss of the password
prevents decryption.
