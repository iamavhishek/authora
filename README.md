# Tokn

Tokn is a private, offline authenticator built with Flutter and BLoC.
Android application ID and Apple bundle ID: `np.com.abhishekd.tokn`.

## Launcher icon generation

```sh
dart run flutter_launcher_icons
dart run tool/generate_launcher_variants.dart
```

The second command generates all Android and iOS accent variants and updates
their launcher configuration using the shared app color palette.

## Offline by design

Code generation, QR processing, storage, and device authentication run locally.
There is no account registration, cloud sync, analytics, or remote verification.
Clarity City is bundled with the app, not downloaded at runtime.

The Android main manifest does not request Internet permission. Debug/profile
builds include it for Flutter development tools. Setting up the development
environment may require Internet access; using Tokn does not. Time-based codes
rely on the phone's clock being correct.

## Features

- Add accounts by scanning a QR code, selecting an image, or entering details
  manually; review the detected details before importing.
- Optional device authentication and screen privacy.
- Light/dark/system appearance, selectable colors, and supported device accents.
- Hide verification codes and optionally show the next TOTP code (off by default).
- Trash with restoration and explicit permanent deletion.
- Multi-step onboarding for appearance and security preferences.

## Supported account types

| Type | Algorithm | Output | Timing |
| --- | --- | --- | --- |
| TOTP | SHA-1, SHA-256, SHA-512 | 6–10 digits | Configurable 15–300 seconds |
| HOTP | SHA-1, SHA-256, SHA-512 | 6–8 digits | Explicit counter advance |
| Steam Guard | SHA-1 | 5 characters | 30 seconds |
| Mobile-OTP (mOTP) | MD5 | 6 hexadecimal characters | 10 seconds |
| Yandex Key (YAOTP) | SHA-256 | 8 lowercase letters | 30 seconds |

HOTP counters advance only on an explicit generation action, not refreshes or
timer ticks. The updated counter is saved before its code is revealed.

Steam support is limited to offline login codes. Server enrollment, trade
confirmations, and market confirmations are not supported.

mOTP and YAOTP are legacy compatibility formats, not recommended for new
credentials. Legacy PINs are prompted for and held for the current unlocked
session unless explicitly saved. Valid PIN syntax does not prove it matches
the provider; Tokn does not verify it with a server.

### Import compatibility

- Standard `otpauth://totp/…` and `otpauth://hotp/…` URIs, including issuer-less
  and service-only labels. HOTP imports require a counter.
- Steam TOTP URIs identified by `encoder=steam`, a `steam` parameter, or the
  Steam issuer. Review the detected type before importing. These use Base32
  secrets; direct Steam/manual enrollment accepts Base64 shared secrets.
- Native `motp://Issuer:account?secret=…` and `otpauth://motp/…` imports.
  mOTP secrets are case-sensitive printable ASCII, 16–1024 characters;
  PINs must contain exactly four digits.
- Yandex full payloads with checksum validation, plus raw keys containing
  exactly 16 decoded bytes. Raw-key enrollment requires `pin_length=4..16`
  or a supplied PIN to establish its length. Importing a PIN does not save it.
  Ordinary Yandex TOTP credentials use the standard TOTP type.
- Base32 setup keys can include whitespace and hyphen separators.

Keys weaker than 128 bits can be imported only after an explicit warning.
See [Yandex compatibility notes](docs/yaotp.md) for format details and vectors.

## Account protection

Enabling device authentication migrates account data to an AES-256-GCM vault.
Its key requires OS authentication through Android Keystore or Apple Keychain.
Migration verifies the new payload before committing; disabling authentication
rotates the key back to device-protected storage. Cached key bytes are cleared
when account access is revoked. Devices without configured device security
cannot enable authenticated storage.

Screen privacy blocks captures on Android and covers app-switcher previews on
iOS; it does not guarantee screenshot blocking on iOS. Unsupported platforms
show the control as unavailable. Weakening security settings requires a warning
confirmation and authentication.

Secret buffers are cleared where practical, but Dart's immutable strings and
garbage collector prevent guaranteed complete memory erasure. This project has
not received an independent security certification.

## Current limitations

- Encrypted backup/export, restore, and bulk migration imports are not yet
  implemented. Keep provider recovery codes securely; do not rely on Tokn as
  your only recovery method.
- No cloud sync, server enrollment, or online code/PIN validation.
- Reference-vector tests do not guarantee compatibility with every provider.
  Real-device authentication and Android/iOS release behavior need device testing.

## Development

Use a Flutter SDK whose bundled Dart version satisfies `^3.13.3`, as declared
in `pubspec.yaml`.

```sh
flutter pub get
flutter run
```

After editing Freezed declarations, regenerate their code:

```sh
dart run build_runner build --delete-conflicting-outputs
```

### Verification

```sh
flutter analyze
flutter test
flutter build apk --debug
```

The latest local verification passed 153 tests with no static-analysis issues.
Tests cover algorithm vectors, enrollment, HOTP persistence, vault migration,
lock/session races, and selected UI flows. This is not a security certification
or a substitute for real-device release testing.

See [architecture](ARCHITECTURE.md) and the [implementation plan](plan.md) for
design context. The plan is not a guarantee that every item is implemented.

## Production signing

Android release builds never fall back to the debug key. Create a private
release keystore, copy `android/key.properties.example` to
`android/key.properties`, and supply the real values locally or through CI.
The real properties file and keystores are excluded from Git.

```sh
flutter build apk --release
```
