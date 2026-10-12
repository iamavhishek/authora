# Security audit — 2026-10-10

Scope: source review of vault encryption/storage, app authentication, lifecycle gating, imports/exports, icon networking, clipboard handling, and Android/iOS/macOS configuration. Findings describe the current checkout. This was not a device penetration test or a comprehensive dependency advisory scan. No production credentials were read. Application code was not changed.

## Findings

### 1. Informational — automatic unlock behavior conflicts with password-entry wording

Evidence: `lib/data/services/security_service.dart:123`, `:138`, `:154`, `:168`; `test/data/services/security_service_test.dart:153`.

Setup persists the actual vault password in secure storage. Both unlock methods retrieve it automatically. Authentication is conditional on the separate app-lock setting; with that setting off, no password, biometric, or app PIN is requested. The security query bloc automatically invokes unlock on startup and resume. The existing test explicitly verifies that saved-password unlock succeeds without a challenge.

Impact: someone holding an unlocked device can open Authora and obtain OTP codes when app lock is disabled. This is an acceptable product choice when the device lock is the intended access boundary and app lock is explicitly optional. Password encryption at rest does not imply that every app opening requires password entry. The issue is the conflicting password-entry wording, not automatic unlock itself; the original High rating overstated the risk without establishing a requirement for mandatory vault authentication.

Fix: document that the vault password encrypts storage and exports, that local unlock credentials are retained in secure storage, and that app lock controls whether opening Authora requires authentication. Update the onboarding/security wording and contradictory README statements. Require a password on every unlock only if the product intends to offer that stronger access boundary; that policy is not necessary merely because the vault is encrypted.

### 2. Medium — remembered unlock is not cryptographically bound to app authentication

Evidence: `lib/data/services/security_service.dart:21`, `:168`; `lib/data/services/secure_account_store.dart:252`; `lib/data/services/account_vault_cipher.dart` device-storage options.

The saved password uses ordinary secure storage without per-use user-presence access control. Password unlock finalization moves the wrapped vault key to device storage via `setAuthenticationRequired(false)`. Biometric/PIN checks therefore protect the control flow, while the saved password and wrapped key remain independently readable through app storage APIs.

Impact: an attacker who can execute code or instrument the app in its security context can skip the software challenge and recover the vault and export password through legitimate storage reads. This does not imply that another sandboxed app can read the records, or that a copied SQLite database alone is decryptable.

Fix: bind the remembered credential/key to a native authentication-protected cryptographic operation on supported platforms. Require a real password when that protection is unavailable. Prefer storing an unlock key over retaining the reusable export password where the product design permits it.

Reference: Android documents authentication-restricted key use at https://developer.android.com/privacy-and-security/keystore.

### 3. Medium — automatic service icons disclose account-provider metadata

Evidence: `lib/ui/core/account_service_icon.dart:47`, `lib/ui/core/the_svg_icon_catalog.dart:19928`, `lib/data/services/service_icon_loader.dart:20`.

Rendering a recognized account automatically requests an issuer-specific SVG from thesvg.org. The server can associate requested service slugs with the client's IP and request timing. No enrollment secret or account label is explicitly included, but the requests reveal which recognized providers appear in the vault. A ten-minute cache does not eliminate disclosure.

Fix: bundle icons locally, or require explicit opt-in with a clear explanation of metadata disclosure. Local assets best match the private/offline positioning.

### 4. Low — remote SVG responses lack resource limits

Evidence: `lib/data/services/service_icon_loader.dart:20`, `lib/ui/core/account_service_icon.dart:51`.

`http.get` buffers the response without a byte limit, and the only content check is whether it contains `<svg`. The returned SVG is parsed on the rendering path. The timeout limits elapsed time, not response size or SVG complexity.

Impact: a compromised icon host or redirected endpoint could cause excessive memory use or expensive parsing. This is a resource-exhaustion finding; no SVG script execution was demonstrated.

Fix: use bundled assets, or stream and cap response size, restrict redirects/origins, validate content, and constrain parsed SVG complexity.

### 5. Low — desktop copied codes do not expire

Evidence: `lib/data/services/security_service.dart:272`, `macos/Runner/MainFlutterWindow.swift`.

Android marks codes sensitive and schedules clipboard clearing; iOS uses local-only pasteboard entries with expiration. macOS does not implement `copySensitiveCode`, so Dart falls back to ordinary clipboard writes without expiration. Other targets without the native method do the same.

Impact: codes can remain available to clipboard readers/history tools after vault locking. HOTP codes may remain useful until consumed; TOTP validity is time-limited.

Fix: implement platform-specific expiration and clear only if the clipboard still contains the value Authora wrote. Explain that third-party clipboard histories cannot be reliably revoked.

## Positive controls observed

- AES-256-GCM vault encryption; vault AAD includes the key identifier and cipher authentication mode.
- Password wrapping/export uses PBKDF2-HMAC-SHA256 with 600,000 iterations and random 16-byte salts; import validates fixed parameters, nonce, and tag sizes.
- Account access checks and session epochs reject stale access across locking; cached vault key bytes are overwritten on clear.
- Drift rejects plaintext account payload writes; legacy plaintext remains in secure storage until encryption migration.
- Imports have a 5 MB file limit and 1,000-account limit. SQL is parsed as data rather than executed; HTML export escapes user text.
- Android backup is disabled and release signing requires configured signing properties.
- Android screenshot controls and iOS app-switcher shielding are implemented; README correctly limits the iOS screenshot claim.

## Remediation of finding 2

Implemented after the audit: `RememberedVaultPassword` stores biometric unlock credentials in a separate Android authentication-required Keystore namespace with per-operation authentication, or an iOS Keychain item requiring user presence. PIN unlock instead decrypts an AES-GCM credential with a PIN-derived key (PBKDF2-HMAC-SHA256, 600,000 iterations). A forged software PIN success cannot release the credential. PIN entropy remains limited; this does not provide hardware-backed PIN brute-force resistance.

Platforms without supported native protection, including macOS, retain no remembered password in biometric-lock mode and require manual vault-password entry. App-lock-disabled automatic access is preserved. Migration verifies the new record before deleting the v1 saved password; existing v2 records never fall back to leftover legacy credentials. Vault locking clears the session password and PIN.

Validation: all 74 focused authentication tests passed, `flutter analyze` reported no issues, and the Android debug APK built successfully. The broader suite exposed ten home-grid/language UI failures outside this change and one outdated credential-flow expectation; the credential fixture was updated and its regression test now passes. Native biometric enforcement was not exercised on a physical device. Existing integration fixtures were updated and analyzed, but device integration tests were not run.

## PIN simplification — 2026-10-11

At the user's request, new PIN-mode remembered passwords now use ordinary secure storage after app PIN verification rather than additional PIN-derived encryption. The PIN itself is now stored in secure storage with persistent retry limits. Older salted verifiers migrate after a successful PIN check. Existing PIN-encrypted credentials migrate after a successful PIN and vault unlock. Native protected biometric unlock remains in place. The software-only authentication concern in finding 2 therefore applies to PIN mode by design; the earlier cryptographic PIN remediation description above is historical.

All 63 relevant PIN, migration, biometric, and lifecycle tests passed. Static analysis and `git diff --check` passed.

## Validation and limits

Finding 3 was addressed on 2026-10-11 with a locally saved “Online service icons” opt-in in onboarding and Settings → Security & privacy. It defaults to off for both new and existing installations. The controls disclose the provider, service-name disclosure, and IP disclosure in English and Nepali. Account cards, the editor, and the icon picker use initials without constructing a remote loader while disabled. Disabling the preference removes remote rendering immediately after the saved setting refreshes; it does not retract requests already sent. All 85 relevant preference, icon, onboarding, and security tests passed; static analysis and `git diff --check` passed. The remote SVG resource-limit finding remains applicable when online icons are enabled.

All 60 focused existing tests passed across `account_vault_cipher_test.dart`, `security_service_test.dart`, `account_payload_storage_test.dart`, and `security_query_bloc_test.dart`. These cover vault encryption, security-service authentication, payload storage migration, and security-query lifecycle behavior. The tests use mocks/in-memory storage and do not establish native Keychain/Keystore enforcement on a physical device. `git diff --check` also passed.

Follow-up device checks should validate authentication-bound key access, desktop lifecycle locking, and export-picker temporary-file behavior. Dependency vulnerability status remains unverified; package currency alone would not establish safety.

PIN and biometrics can now be enabled together. Startup prefers the protected biometric read; cancellation stays locked and requires explicitly choosing the PIN path. Dual mode retains an ordinary secure-storage copy for the software-gated PIN fallback, so the PIN-mode limitation also applies when both methods are enabled.

Android follow-up: flutter_secure_storage 11.2.0 can retain a decrypted cipher after migration even for per-operation biometric stores. The Android build patches a generated copy of the plugin to ignore that cache when requireBiometricsPerOperation is enabled. Native regression tests cover migration-cache denial and ordinary-store caching. The biometric prompt accepts strong biometrics and offers cancellation; the separate app PIN remains the explicit fallback.

Authentication coordination was moved to `AuthBloc` on 2026-10-11. Settings
queries no longer initiate unlocks, and onboarding password setup completes in
the existing authenticated session. Trusted native prompts hide the UI without
disposing onboarding or restarting authentication; actual background transitions
still clear the vault key and invalidate pending work. Android protected writes
are verified with a presence check rather than a second authenticated read. A
fresh, empty biometric namespace records its selected cipher algorithms before
initialization so it does not trigger legacy-cipher migration authentication;
existing namespaces retain normal migration and recovery behavior.

Validation for the AuthBloc change: all 110 focused Flutter tests and four
Android storage regression tests passed; static analysis and the Android debug
build passed. The full Flutter suite reported 366 passes and 10 failures in
home-layout and language-selection expectations. The macOS integration run
confirmed onboarding completion, backup flows, and PIN setup/unlock/removal
before its desktop biometric expectation was corrected; the subsequent rerun
stalled during the device-protection UI step and was stopped. A connected
Android device was unavailable for a final native prompt check.
