# Authora Multi-Algorithm Authenticator Plan

> **Status update (2026-11-12):** Mobile-OTP (mOTP) and legacy Yandex Key
> (YAOTP) support was removed. Existing rows are deleted on the first vault
> read; new imports are rejected. The mOTP/YAOTP sections below are historical
> design notes only.

## 1. Goal

Extend Authora from a TOTP-only authenticator into an offline authenticator that supports:

- TOTP (time-based): SHA-1, SHA-256, and SHA-512
- HOTP (counter-based): SHA-1, SHA-256, and SHA-512 where the imported format requests them
- Steam Guard offline login codes
- Mobile-OTP (mOTP)
- Yandex:
  - Current Yandex RFC-compatible TOTP accounts
  - Legacy proprietary Yandex Key / YAOTP accounts (`otpauth://yaotp`)

This plan deliberately does **not** include:

- Steam account enrollment, revocation, QR login approval, trade confirmations, or market confirmations
- Yandex online enrollment or account recovery
- Cloud sync or exporting secrets without a separately designed encrypted backup format
- Server-side OTP verification

Those features require network APIs, account credentials, recovery material, and a much larger threat model. Steam support in this plan means generating the five-character offline Steam Guard login code from an already provisioned shared secret.

## 2. Standards and compatibility baseline

Use these as the source of truth:

- RFC 4226 for HOTP, counter encoding, dynamic truncation, digits, and official vectors.
- RFC 6238 for TOTP, time-step calculation, SHA-1/SHA-256/SHA-512, and official vectors.
- RFC 4648 for canonical Base32 decoding.
- The Key URI Format conventions for `otpauth://totp` and `otpauth://hotp`. It is a compatibility convention, not an IETF RFC, so test against real exports.
- A clean-room, documented Steam Guard implementation and published cross-implementation vectors. Do not copy GPL implementation code into Authora unless Authora's licensing is intentionally made compatible.
- The historical Mobile-OTP algorithm specification and cross-implementation vectors.
- For legacy YAOTP, use independently documented behavior and verified vectors. There is no stable public IETF specification, so support must stay behind a clearly named compatibility module.

Important security policy:

- A syntactically valid secret is not necessarily a strong secret.
- Decode Base32 first, then measure decoded bytes.
- RFC HOTP/TOTP credentials below 16 decoded bytes are below RFC 4226's 128-bit minimum.
- Recommend at least 20 random bytes for SHA-1 TOTP/HOTP. For RFC 6238 interoperability, prefer a key length matching the HMAC output: 20/32/64 bytes for SHA-1/SHA-256/SHA-512.
- Weak imported credentials may be supported for compatibility, but only after an explicit warning. Never label them compliant or secure.
- mOTP and legacy YAOTP are compatibility algorithms, not recommended choices for new credentials.

## 3. Architecture decision

Keep the repository -> BLoC -> UI rule documented in `ARCHITECTURE.md`. Do not let widgets parse URIs, calculate codes, mutate counters, or access secure storage.

Replace the single `TotpService` assumption with four responsibilities:

```text
EnrollmentParser
    -> parses/validates input into an AuthenticatorAccount

OtpEngineRegistry
    -> selects the correct pure algorithm engine

AuthenticatorRepository
    -> owns encrypted persistence and atomic state changes

Authenticator Query/Mutation BLoCs
    -> expose safe UI state and user commands
```

Recommended layout:

```text
lib/
  domain/
    models/
      authenticator_account.dart
      authenticator_kind.dart
      hash_algorithm.dart
      generated_code.dart
      secret_strength.dart
    use_cases/
      generate_auth_code.dart
      assess_secret_strength.dart
  data/
    repositories/
      authenticator_repository.dart
    services/
      enrollment_parser.dart
      otp/
        otp_engine.dart
        hotp_engine.dart
        totp_engine.dart
        steam_engine.dart
        motp_engine.dart
        yaotp_engine.dart
        base32_codec.dart
      secure_account_store.dart
      account_vault_cipher.dart
  presentation/ or ui/features/
    authenticator/
      bloc/
        query/
        mutation/
```

The project currently calls its BLoC layer `presentation` in parts and its views `ui`. Preserve the existing locations unless doing a separate mechanical folder migration. Algorithm support must not be combined with an unrelated directory rewrite.

## 4. Domain model redesign

The current `AuthAccount` assumes every account has `digits`, `period`, and `algorithm`. That cannot safely describe HOTP counters, mOTP PIN behavior, or YAOTP metadata.

Use a versioned discriminated model. A Freezed sealed union is preferred, but a single model with a typed configuration union is also acceptable.

Conceptual shape:

```dart
@freezed
sealed class AuthenticatorConfig with _$AuthenticatorConfig {
  const factory AuthenticatorConfig.totp({
    required HashAlgorithm algorithm,
    required int digits,
    required int periodSeconds,
  }) = TotpConfig;

  const factory AuthenticatorConfig.hotp({
    required HashAlgorithm algorithm,
    required int digits,
    required int counter,
  }) = HotpConfig;

  const factory AuthenticatorConfig.steam({
    @Default(30) int periodSeconds,
  }) = SteamConfig;

  const factory AuthenticatorConfig.motp({
    @Default(10) int periodSeconds,
    required MotpPinPolicy pinPolicy,
    String? encryptedPin,
  }) = MotpConfig;

  const factory AuthenticatorConfig.yaotp({
    required int pinLength,
    @Default(30) int periodSeconds,
  }) = YaotpConfig;
}
```

Account fields:

- `schemaVersion`
- stable random `id`
- `issuer`
- `label`
- `kind` or the serialized config discriminator
- `secret`: preserved in the representation required by that format
- typed `config`
- `createdAt` if desired for audit/sorting
- `deletedAt` for the existing Trash system

Rules:

- Do not use arbitrary strings for algorithms. Define `HashAlgorithm.sha1`, `.sha256`, and `.sha512` and serialize stable lowercase wire names.
- Keep counters as non-negative 64-bit values. Dart `int` is sufficient on mobile, but validate against `0 <= counter <= 0x7fffffffffffffff` unless unsigned 64-bit handling is implemented explicitly.
- Never include secrets, PINs, recovery codes, or generated codes in `toString`, equality failure messages, logs, analytics, crash metadata, or BLoC event output.
- Preserve mOTP secret case because its historical calculation hashes text rather than decoding a Base32 key.
- YAOTP should retain the original encoded blob if that is what the compatibility algorithm validates.

## 5. Storage schema and migration

### 5.1 New schema

Introduce an explicit vault payload version rather than relying on the presence of fields:

```json
{
  "schemaVersion": 2,
  "accounts": [
    {
      "id": "...",
      "issuer": "Example",
      "label": "user@example.com",
      "secret": "...",
      "config": {
        "type": "totp",
        "algorithm": "sha1",
        "digits": 6,
        "periodSeconds": 30
      },
      "deletedAt": null
    }
  ]
}
```

The entire payload remains inside the existing encrypted account vault. Do not create a second plaintext store for counters, mOTP PINs, token types, or metadata that reveals account providers.

### 5.2 Migration from current accounts

On first authenticated read of the old list format:

1. Decode using the old `AuthAccount` schema.
2. Map every old account to `TotpConfig` using its stored algorithm, digits, and period.
3. Preserve IDs, labels, issuer, secret, and `deletedAt` exactly.
4. Validate all migrated objects before writing.
5. Write through the existing staged/pending/primary transactional path.
6. Read and decrypt the newly written payload and compare semantic equality.
7. Only then remove obsolete data/key material.
8. If any step fails, retain the old payload and surface a recoverable migration error.

Migration must be idempotent and serialized with account mutations. Add fixtures for schema v1, schema v2, interrupted staging writes, corrupted payloads, locked reads, and app backgrounding during migration.

### 5.3 HOTP transactional requirement

HOTP is stateful. A counter must never change because a widget rebuilt, a list refreshed, the app resumed, or the timer ticked.

Define one explicit repository operation:

```dart
Future<GeneratedCode> advanceHotp(String accountId)
```

Recommended behavior:

1. Acquire the repository mutation queue.
2. Read and validate the authenticated vault session epoch.
3. Locate the HOTP account.
4. Reject counter overflow.
5. Calculate the code for the current counter or next counter according to one documented UI convention.
6. Persist the next counter using the staged atomic write.
7. Re-check the vault session epoch.
8. Only after persistence succeeds, return the generated code and counter to the BLoC.

Choose and document one convention. Recommended: an imported counter is the next counter to use; tapping **Generate code** returns the code for that counter and atomically persists `counter + 1`. The card then labels the returned value `Counter N` and does not generate another value until the next explicit tap.

Never increment on copy unless the product intentionally defines copy as consumption. A safer flow is Generate -> display -> Copy, where only Generate advances.

## 6. Algorithm engines

All engines should be pure Dart functions with injected timestamps where relevant. They must not read the clock, storage, platform channels, or UI directly. This makes official vectors deterministic.

Common interface:

```dart
abstract interface class OtpEngine<C extends AuthenticatorConfig> {
  GeneratedCode generate({
    required AuthenticatorAccount account,
    required C config,
    required DateTime now,
    String? pin,
    int? counter,
  });
}
```

A registry or exhaustive switch selects the engine. Use an exhaustive switch so adding a new config causes compile-time failures at unhandled call sites.

### 6.1 Shared HOTP primitive

Implement or wrap one audited HOTP primitive:

1. Decode and validate the secret.
2. Encode the counter as exactly eight bytes, unsigned, big-endian.
3. Calculate HMAC with the configured hash.
4. Use RFC dynamic truncation: low four bits of the last digest byte as offset.
5. Mask the selected 31-bit integer.
6. Reduce modulo `10^digits`.
7. Left-pad with zeroes.

Even if the existing `otp` dependency remains, place it behind Authora's own interface and run Authora-owned RFC vectors. A dependency upgrade should not silently alter behavior.

### 6.2 TOTP

Calculate:

```text
counter = floor((unixSeconds - T0) / periodSeconds)
code = HOTP(secret, counter, algorithm, digits)
```

Initial supported values:

- `T0 = 0`
- algorithms SHA-1, SHA-256, SHA-512
- digits 6 or 8 for URI compatibility
- period 15 through 300 seconds, while defaulting to 30

Do not count Base32 text length as secret strength. Decode it and assess byte length. Validate canonical padding and trailing bits where possible.

Use a single shared clock/ticker in the query BLoC. Compute the next boundary and schedule one update for all time-based accounts. Do not create a periodic timer or animation controller per card.

### 6.3 HOTP

Parse `otpauth://hotp/...` and require the `counter` query parameter. Reject missing, negative, nonnumeric, or overflowing counters. Default algorithm and digits only where the Key URI convention permits.

SHA-256/SHA-512 HOTP are ecosystem extensions rather than the core RFC 4226 SHA-1 profile. Support them when explicitly imported, test them independently, and describe them as compatible extensions.

UI requirements:

- No countdown rail.
- Show the current/last-generated code and counter number.
- Provide an explicit `Generate next code` action.
- Warn before manually changing the counter.
- Advanced edit action: set a higher counter for resynchronization.
- Moving a counter backwards requires device authentication plus a strong replay warning.

### 6.4 Steam Guard

Steam codes use a time-based HMAC-SHA1 construction with a 30-second step, followed by Steam's custom five-character mapping rather than decimal truncation.

Plan:

1. Accept `otpauth://totp/...` only when an explicit Steam encoder marker is present, plus a dedicated manual Steam option.
2. Accept an imported Steam shared secret in its documented encoding; normalize it once during parsing.
3. Generate the time counter at 30 seconds.
4. Calculate HMAC-SHA1 and dynamic truncation.
5. Map the result into Steam's documented 26-character alphabet for exactly five output characters.
6. Display as a five-character code without numeric grouping.

Do not infer Steam solely from issuer text unless offered as a confirmation to the user. A normal service named “Steam” could still use ordinary TOTP.

Explicitly document that offline code generation does not implement Steam confirmations or account enrollment. Avoid storing Steam identity secrets, revocation codes, OAuth tokens, cookies, or device IDs because they are unnecessary for this scope.

### 6.5 Mobile-OTP (mOTP)

Historical mOTP calculation:

```text
step = floor(unixSeconds / 10)
digest = MD5_HEX(decimal(step) + initSecret + pin)
code = first 6 lowercase hexadecimal characters
```

Compatibility fields:

- init secret: exactly 16 hexadecimal characters, preserving case if required by the imported implementation
- PIN: exactly four decimal digits for the canonical profile
- period: 10 seconds
- output: six lowercase hexadecimal characters

Security UX:

- Label mOTP as `Legacy` in add/edit screens.
- Explain that MD5 and a 64-bit init secret are retained only for compatibility.
- Default to `Ask for PIN when revealing code`, so the PIN is not stored beside the init secret.
- If a user chooses to store the PIN, require device authentication, show a warning that possession of the unlocked vault is then sufficient to generate the code, and keep it only inside the encrypted vault.
- Never cache an entered PIN beyond the unlocked foreground session. Store it in a disposable controller/state object, clear it on lock/background, and avoid immutable Strings where a wipeable representation is practical.

Because mOTP updates every 10 seconds, ensure the shared ticker handles mixed periods without one timer per account.

### 6.6 Yandex

Treat two formats separately.

#### Current Yandex TOTP

If Yandex supplies a normal `otpauth://totp` URI, store it as ordinary TOTP. Do not convert it to YAOTP based on the issuer name.

#### Legacy YAOTP

Recognize only the dedicated `otpauth://yaotp` scheme/type. Expected compatibility behavior includes:

- Yandex-formatted Base32 payload containing key and metadata
- user PIN with a validated length, commonly 4–16 digits
- 30-second period
- eight lowercase alphabetic output characters
- SHA-256-related proprietary derivation and known leading-zero compatibility behavior

Before implementation, create a focused research spike:

1. Collect at least two independent implementations and several known input/time/PIN/output vectors.
2. Confirm the decoded payload structure, CRC validation, PIN-length extraction, byte order, character mapping, and leading-zero behavior.
3. Write a short algorithm note under `docs/yaotp.md` with citations and no copied implementation code.
4. Review source licenses. Reimplement from the specification/observed behavior rather than copying GPL code into a differently licensed app.
5. Do not release YAOTP until the same vectors pass on Android and iOS release builds.

PIN handling should follow the mOTP policy: prompt by default, optionally store only after an authenticated warning. Clear session PIN state whenever Authora locks.

## 7. Enrollment parsing and validation

Create an `EnrollmentParser` returning either a typed account draft or a typed failure. It should parse:

- `otpauth://totp`
- `otpauth://hotp`
- explicitly supported Steam URI/import forms
- mOTP manual/import form
- `otpauth://yaotp`

Do not make parsing decisions in widgets.

Validation order:

1. Limit raw enrollment size before parsing.
2. Parse URI without throwing implementation details to the UI.
3. Match scheme/type exactly and case-normalize only fields whose format permits it.
4. Percent-decode label and query fields once.
5. Validate issuer and account label length.
6. Decode/validate the secret using the format-specific codec.
7. Validate typed parameters.
8. Assess strength and produce warnings separately from fatal errors.
9. Generate a test code with an injected fixed timestamp/counter.
10. Return a typed draft; persist only after required warnings are confirmed.

Typed outcomes should distinguish:

- unsupported token type
- malformed URI
- malformed Base32/hex secret
- missing HOTP counter
- unsupported hash
- unsupported digits/period
- weak but importable secret
- legacy algorithm warning
- invalid YAOTP payload/CRC/PIN length
- duplicate account

Duplicate detection must include token type and identity. Two HOTP accounts with the same label but different secrets/counters should not be silently collapsed. Do not compare or expose raw secrets in UI error messages.

## 8. UI and interaction plan

### 8.1 Add-account sheet

Keep Scan, Gallery, and Manual. After parsing, show a review screen before saving:

- service and account name
- detected token type
- algorithm, digits, and period/counter where applicable
- security status: Standard, Weak secret, or Legacy format
- any action required, such as mOTP/Yandex PIN policy

Manual token type selector:

- TOTP
- HOTP
- Steam
- Mobile-OTP (Legacy)
- Yandex Key (Legacy)

Reveal only relevant fields:

- TOTP: secret, algorithm, digits, period
- HOTP: secret, algorithm, digits, initial counter
- Steam: shared secret
- mOTP: init secret, PIN handling
- YAOTP: Yandex payload, required PIN/PIN policy

Weak RFC secret dialog:

- State the decoded strength in bits.
- State that RFC 4226 requires at least 128 bits and recommends 160 bits.
- Offer Cancel and `Import weak key`.
- Do not show this warning for mOTP/YAOTP as if they were RFC credentials; show their dedicated legacy warning instead.

### 8.2 Home cards

Use a common shell plus type-specific content:

- TOTP: numeric code, optional next code, countdown border.
- Steam: five-character code, countdown border, no numeric grouping.
- HOTP: no countdown; counter label and Generate button.
- mOTP: PIN-required/reveal state, six hex characters, 10-second countdown when active.
- YAOTP: PIN-required/reveal state, eight letters, 30-second countdown when active.

Add a small type badge only when useful (HOTP, Steam, Legacy). Avoid cluttering normal TOTP cards.

Copy behavior:

- Copy only the visible generated code.
- Keep the existing timed clipboard clearing behavior.
- HOTP copy must not increment the counter.
- Hidden-code mode applies to every token type.
- “Show next code” applies only to deterministic time-based types where it is useful; keep it disabled for HOTP and PIN-not-entered legacy accounts.

### 8.3 Edit and delete

- Editing labels is low risk.
- Editing secret/type/algorithm/counter/PIN creates a credential replacement flow and requires device authentication when device auth is enabled.
- Never mutate a type in place if that would reinterpret the same secret. Build and validate a replacement config first, then atomically save.
- Trash preserves all token state, including HOTP counter, until permanent deletion.
- Permanent deletion rotates/rewrites the encrypted vault as it does now and must eliminate obsolete serialized secret material.

## 9. BLoC changes

### Query BLoC

Responsibilities:

- Load safe account view models after vault unlock.
- Maintain one shared time tick for all time-based accounts.
- Generate display codes through the repository/use case.
- Never expose raw secrets or stored PINs in state.
- Clear codes, accounts, transient PINs, and timers immediately on lock/background.

The state should carry display models, not `AuthAccount` objects containing secrets.

### Mutation BLoC

Add events for:

- import parsed enrollment
- add manual typed account
- confirm weak credential import
- advance HOTP
- update HOTP counter
- replace credential configuration
- set/change legacy PIN policy
- delete/restore/permanently delete

Use restartable/droppable event behavior intentionally:

- Enrollment submission: droppable or serialized to prevent double-add.
- HOTP advancement: serialized/droppable per account; never process concurrent taps.
- Delete/restore: use the repository's existing mutation serialization.
- Query refresh after successful mutation only.

Do not represent a generated HOTP code as generic mutation “success” that can be replayed after navigation. Include a one-time operation ID or consume it into query state safely.

## 10. Security and memory requirements

- Keep every secret and optional stored PIN inside the authenticated encrypted vault.
- Do not store account secrets in SharedPreferences, logs, route arguments, restoration state, screenshots, clipboard, or analytics.
- Preserve current screen privacy and device-auth behavior.
- Locking must clear the vault key and all derived/display codes.
- Native picker/auth lifecycle exemptions must not allow codes to remain available after an actual background lock.
- Do not cache HMAC objects or decoded secrets globally.
- Use short-lived byte buffers for decoded secrets and wipe mutable buffers after calculation when supported.
- Avoid retaining secret-bearing domain models inside long-lived widget closures.
- Use one ticker for all cards; dispose it in BLoC close.
- Do not create timers in list items.
- Bound URI, label, secret, and imported file sizes before allocation-heavy decoding.
- HOTP counter writes must remain serialized and vault-session checked.
- Any stored mOTP/YAOTP PIN is equivalent to storing another secret and must receive identical vault protection.
- Keep unsupported Steam network credentials entirely out of the model.

## 11. Testing strategy

### 11.1 Unit tests

HOTP:

- All RFC 4226 official counters/codes.
- Leading-zero output.
- big-endian counter encoding.
- counter zero, large counter, and overflow rejection.
- SHA-256/SHA-512 extension vectors from an independent implementation.

TOTP:

- Every RFC 6238 timestamp for SHA-1, SHA-256, and SHA-512.
- 6- and 8-digit output.
- boundary immediately before/at/after rollover.
- non-default periods.
- canonical Base32 and lowercase/space normalization.

Steam:

- Multiple independent secret/time/code vectors.
- exact custom alphabet and five-character length.
- rollover boundaries.

mOTP:

- Published init-secret/PIN/time vectors.
- exact 10-second steps.
- lowercase six-character hex output, including leading zeroes.
- case preservation.
- PIN validation and session clearing.

YAOTP:

- Independent known vectors for several timestamps and PIN lengths.
- CRC and payload-length rejection.
- leading-zero compatibility case.
- eight lowercase letters.

Parser:

- Valid and invalid URI fixture for every type.
- maliciously large input.
- duplicate and conflicting query fields.
- invalid percent encoding.
- padding/trailing-bit Base32 cases.
- decoded secret-strength classification.
- issuer label/query mismatch behavior.

Repository/storage:

- v1 -> v2 migration and rollback.
- encrypted round trip for every config variant.
- no secret in plaintext storage.
- lock during read/write/migration.
- concurrent HOTP taps increment exactly once per successful operation.
- failed write does not show a code for an unpersisted counter.
- Trash round trip preserves HOTP counter.

### 11.2 BLoC tests

- Mixed time periods update from one clock source.
- HOTP does not change on refresh/rebuild/resume.
- double Generate taps do not reuse or skip unexpectedly.
- lock clears display codes and transient PIN state.
- stale async results cannot repopulate state after lock.
- warnings must be confirmed before importing weak/legacy credentials.

### 11.3 Widget tests

- Type-specific manual fields.
- Review screen and weak/legacy warning dialogs.
- HOTP card has no timer and exposes explicit Generate.
- Copy does not advance HOTP.
- each output format is rendered correctly.
- hidden-code and next-code settings apply only where supported.
- accessibility labels never read secrets or PINs.

### 11.4 Integration/device tests

- Scan and gallery import for TOTP, HOTP, and supported custom URIs.
- Unlock, background, native picker, biometric prompt, and notification-panel flows.
- Process death after HOTP advancement.
- Upgrade a real encrypted v1 vault containing active and trashed accounts.
- Android/iOS release-mode verification of all algorithms.
- Timezone changes must not alter codes; only Unix time matters.
- Clock rollback/forward behavior is visible and does not mutate stored credentials.

## 12. Implementation phases

### Phase 0: Compatibility research and fixtures

- Freeze current behavior with regression tests.
- Collect RFC vectors and independent Steam/mOTP/YAOTP fixtures.
- Write algorithm notes and license review.
- Decide exact URI variants Authora will accept.

Exit gate: every planned algorithm has trustworthy vectors; otherwise defer that algorithm.

### Phase 1: Typed domain and v2 vault

- Add enums/config union/new account model.
- Add schema envelope and v1 migration.
- Update secure store validation.
- Keep UI functioning with migrated TOTP accounts only.

Exit gate: existing users upgrade without data loss; all current tests pass.

### Phase 2: Internal HOTP/TOTP core

- Add Base32 codec and strength assessment.
- Add shared HOTP primitive and TOTP engine.
- Add RFC vectors.
- Replace direct `otp` package calls behind the engine interface.

Exit gate: all RFC vectors pass and generated existing TOTP codes are unchanged.

### Phase 3: HOTP product support

- Parse/import HOTP URIs.
- Add atomic counter operation.
- Add manual form and HOTP card.
- Add concurrency, failure, and process-death tests.

Exit gate: no UI lifecycle event can advance a counter.

### Phase 4: Steam offline codes

- Implement and vector-test Steam engine.
- Add explicit Steam import/manual selection.
- Add display/copy behavior.

Exit gate: codes match at least two independent implementations across rollover boundaries.

### Phase 5: mOTP legacy support

- Implement mOTP engine and PIN policy.
- Add legacy warning and session PIN handling.
- Add 10-second UI behavior.

Exit gate: PIN is absent from logs/state serialization and cleared on lock.

### Phase 6: Yandex support

- Treat ordinary Yandex TOTP as normal TOTP.
- Complete YAOTP research spike.
- Implement payload validation, derivation, PIN handling, and UI only after vectors are available.

Exit gate: verified compatibility vectors pass; unsupported Yandex QR variants fail with a precise message rather than importing incorrectly.

### Phase 7: Hardening and release

- Full static analysis and test suite.
- Release builds on Android/iOS.
- Memory profiling with hundreds of mixed accounts.
- Security review of logs, screenshots, clipboard, storage, lock races, and counter races.
- Migration rehearsal from the last production build.
- Update privacy/security documentation and user-facing compatibility list.

## 13. Definition of done

The feature is complete only when:

- All five families generate codes matching authoritative or independently verified vectors.
- TOTP/HOTP support SHA-1, SHA-256, and SHA-512 as promised.
- Weak RFC secrets and legacy algorithms are accurately warned about.
- HOTP counters are atomic, persistent, explicit, and unaffected by UI lifecycle events.
- Existing encrypted TOTP accounts and Trash entries migrate without data loss.
- No BLoC/UI state exposes account secrets or stored PINs.
- Lock/background clears codes, keys, and transient PINs.
- One shared ticker handles all time-based accounts without per-card timers.
- Scan, Gallery, and Manual enrollment provide typed review before saving.
- Steam scope is clearly described as offline login-code generation only.
- Modern Yandex TOTP and legacy YAOTP are never confused.
- Flutter analysis, unit tests, widget tests, integration tests, and Android/iOS release builds pass.

## 14. Recommended delivery order

Implement TOTP/HOTP core and schema migration first, then HOTP UI, Steam, mOTP, and finally YAOTP. YAOTP has the highest specification and interoperability risk, while HOTP changes persistence semantics and therefore deserves completion before adding more display-only algorithms.

## 15. Reference links

- RFC 4226 (HOTP): https://www.rfc-editor.org/rfc/rfc4226.html
- RFC 6238 (TOTP): https://www.rfc-editor.org/rfc/rfc6238.html
- RFC 4648 (Base32): https://www.rfc-editor.org/rfc/rfc4648.html
- Steam Guard user-facing behavior: https://help.steampowered.com/en/faqs/view/7EFD-3CAE-64D3-1C31
- Historical Mobile-OTP project: https://motp.sourceforge.net/
- Yandex current password + OTP documentation: https://yandex.ru/support/id/ru/authorization/password-plus-otp

Third-party implementations can help construct interoperability fixtures, but their code and licenses must be reviewed before reuse. Do not treat a single implementation as a specification for Steam or YAOTP.
