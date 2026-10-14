<p align="center">
  <img src="sore_assets/ios/app-icon-1024.png" width="112" height="112" alt="Authora app icon">
</p>

# Authora

Authora is a private, offline authenticator built with Flutter and BLoC.
Android application ID and Apple bundle ID: `np.com.abhishekd.authora`.

## Screenshots

Real app screens captured in the iOS simulator, with fictitious accounts and
public demonstration keys.

<p align="center">
  <img src="sore_assets/ios/screenshots/01-home-light.png" width="30%" alt="Authora in light mode showing authenticator codes">
  <img src="sore_assets/ios/screenshots/02-security-light.png" width="30%" alt="Authora security settings with biometrics and app PIN">
  <img src="sore_assets/ios/screenshots/03-backups-light.png" width="30%" alt="Authora encrypted backups and account transfer options">
</p>
<p align="center">
  <img src="sore_assets/ios/screenshots/04-home-dark.png" width="30%" alt="Authora in dark mode showing authenticator codes">
  <img src="sore_assets/ios/screenshots/05-security-dark.png" width="30%" alt="Authora security settings in dark mode">
  <img src="sore_assets/ios/screenshots/06-backups-dark.png" width="30%" alt="Authora encrypted backups in dark mode">
</p>

Store graphics and original captures are in [sore_assets](sore_assets/README.md),
separated into [iOS](sore_assets/ios) and [Android](sore_assets/android).
The Android folder contains the Play Store icon and feature graphic; Android
screenshots have not yet been captured.

## Launcher icon generation

```sh
dart run flutter_launcher_icons
```

This generates the fixed Authora icon for each supported platform.

## Offline by design

Code generation, QR processing, storage, and device authentication run locally.
There is no account registration, cloud sync, analytics, or remote verification.
Clarity City is bundled with the app, not downloaded at runtime.

The Android main manifest does not request Internet permission. Debug/profile
builds include it for Flutter development tools. Setting up the development
environment may require Internet access; using Authora does not. Time-based codes
rely on the phone's clock being correct.

## Features

- Add accounts by scanning a QR code, selecting an image, or entering details
  manually; review the detected details before importing.
- Optional device authentication and screen privacy.
- Light/dark/system appearance, selectable colors, and supported device accents.
- Hide verification codes and optionally show the next TOTP code (off by default).
- Optional copying while codes are hidden, with authentication required to enable it.
- Sort accounts by name or added date, newest or oldest first.
- Trash with restoration and explicit permanent deletion.
- Multi-step onboarding with required vault password setup, appearance, and security preferences.
- Password-encrypted `.authora` backups with import previews.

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
the provider; Authora does not verify it with a server.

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
Yandex compatibility is covered by the account-engine tests.

Online service icons are off by default. Enable them during onboarding or in
Settings → Security & privacy to download logos from thesvg.org. Requests reveal
service names and your IP address to that provider. With the option off, account
cards, the editor, and the icon picker use initials without requesting logos.
The preference is saved locally and is not imported from backups.

## Account protection

Onboarding requires a confirmed vault password of 8–64 characters containing an
uppercase letter, a lowercase letter, a number, and a special character. Existing
installations also complete password setup. The password protects a random
database key, wrapped with AES-256-GCM and PBKDF2 (600,000 rounds). On
Android, iOS, macOS, Linux and Windows, native SQLCipher encrypts the entire account database,
including Trash, notes, tags, order and stored legacy PINs. Drift exposes normal
account rows within that encrypted database; routine reads and updates do not
perform per-account Dart encryption.

Routine unlock releases the random database key from the selected secure-storage
credential and passes it to SQLCipher as a raw 256-bit key. It does not run
PBKDF2. Explicit password unlock and `.authora` backups still use PBKDF2. SQLCipher
is checked at runtime; an ordinary SQLite build is rejected. Locking invalidates
the session, closes the connection and clears owned key buffers where possible.

Migration reads the old AES vault (including encrypted account-row manifests),
copies it into a separate SQLCipher database, and verifies all records and tags.
Only then does it commit the new database pointer and remove the obsolete
payloads. A failed migration retains the legacy vault for retry. Unsupported
platforms keep the previous encrypted-vault backend.

Authora restores access at startup and after background locking according to the
selected app-lock method (see remembered-unlock behavior below).
Optional device authentication adds OS protection through Android Keystore or
Apple Keychain. Disabling device authentication preserves password protection.
Migration verifies the new payload before committing; cached keys and the
session password are cleared when account access is revoked.

Encrypted `.authora` exports explicitly request and verify the current vault password. Importing
one on another device requires the source export password; imported accounts are
then stored in the destination's own vault. JSON, SQL, and printable HTML exports
contain unencrypted account keys. Exported backups omit Trash and stored legacy
PINs. The export and encryption implementations document the version 1 backup envelope.

Screen privacy blocks captures on Android and covers app-switcher previews on
iOS; it does not guarantee screenshot blocking on iOS. Unsupported platforms
show the control as unavailable. Weakening security settings requires a warning
confirmation and authentication.

Secret buffers are cleared where practical, but Dart's immutable strings and
garbage collector prevent guaranteed complete memory erasure. This project has
not received an independent security certification.

## Current limitations

- Keep provider recovery codes securely; a forgotten vault/export password
  cannot be reset to recover encrypted account keys.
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

Tests cover algorithm vectors, enrollment, HOTP persistence, vault migration,
lock/session races, and selected UI flows. This is not a security certification
or a substitute for real-device release testing.

The vault-password integration test runs the actual app with isolated in-memory
storage, real repositories, and real encryption. It exercises onboarding, the
live password checklist, background locking, wrong-password rejection, account
restoration, and password-encrypted export round trips. It does not touch your
saved accounts or test OS keychain/biometric behavior.

```sh
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/vault_password_test.dart -d macos
```

Use an Android or iOS device ID instead of `macos` to run on that platform.
For interactive Flutter Driver exploration with the same isolated fixture:

```sh
flutter run -t integration_test/driver_app.dart -d macos
```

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

## Attribution

Brand SVG icons are provided by [The SVG](https://thesvg.org/).

Opening encrypted backups
-------------------------

On macOS, iOS, and Android, Authora registers as a handler for `.authora` backups.
Open a backup with Authora from Finder or your device's file manager. Complete
onboarding or unlock the vault first; the import page then asks for the backup's
password and shows a preview. Accounts are added only after confirmation.
Android accepts the Authora MIME type, generic binary/unknown document-provider
URIs, and named `.authora` files. The actual display name is validated before
import. Legacy `.tokn` files and existing encrypted/JSON/SQL backup formats remain
importable. Install/rebuild the app to register the file handler;
hot reload alone cannot update operating system associations.

The package ID changed from `np.com.abhishekd.tokn` to
`np.com.abhishekd.authora`. Authora installs separately from Tokn and cannot
read its private vault. Export a backup from Tokn and import it into Authora.

Authentication is coordinated by `AuthBloc`: startup unlock, PIN fallback,
password setup, and lifecycle locking share one session. `SecurityQueryBloc`
loads preferences without initiating authentication. Native authentication
prompts temporarily hide the app while preserving the current form; a real
background transition locks the vault and invalidates pending unlock work.
Android password setup performs one protected write and checks its presence
without a second authenticated read.

Legacy vault migration and backup AES-GCM encryption/decryption and PBKDF2
password derivation run in `compute` workers using Dart cryptography. Native
SQLCipher handles current account storage. Secure storage and biometric
prompts stay on the root isolate. Existing vault and backup formats remain
compatible, and background locks invalidate pending crypto results.

Password setup opens on its own screen after the onboarding pages. The vault
password encrypts the account key and `.authora` exports. With app lock disabled,
a local secure-storage credential permits automatic unlock.

With biometric app lock enabled, Android/iOS store the database-key credential in
native authentication-protected storage; retrieving it requires an authenticated
cryptographic operation. The protected read supplies the startup authentication
prompt, so opening the vault does not also trigger a separate biometric prompt. On platforms without supported protected storage
(including macOS), biometric app lock also requires entering the vault password
on each unlock; no reusable password is retained on disk in that mode.

With app PIN lock enabled, Authora verifies the entered PIN against the PIN saved directly
in secure storage, including persistent retry limits. After verification,
it reads the database-key credential from ordinary secure storage. The PIN is
an app-access check and does not cryptographically bind the database key to the PIN. Biometric
unlock retains its native authentication-protected storage. Both methods can be
enabled together: Authora tries biometrics first, and canceling leaves a Use PIN
option on the lock screen. Disabling biometrics keeps the PIN; removing the PIN
keeps biometric app lock enabled when selected. In dual mode a separate
secure-storage database-key copy supports the software-gated PIN fallback.

Older PIN-encrypted remembered passwords are decrypted once using the verified
PIN, checked against the vault, and rewritten to the simpler secure-storage
record after successful unlock. Incorrect or canceled PIN attempts leave the
old record intact.

Existing saved passwords are replaced by database-key credentials after successful
SQLCipher migration: the replacement is
verified before the legacy record is deleted. Failed protected reads never
fall back to legacy credentials. Changing lock methods rewrites the remembered
credential under the selected protection. Imported backups still require their
source password. Local unlock credentials never appear in exported files.

### SQLCipher native storage verification

`flutter test integration_test/sqlcipher_storage_test.dart -d macos` checks the
actual bundled SQLCipher engine, 100-account persistence, encrypted file contents, raw-key
reopening, wrong-key rejection and transaction rollback. Host migration tests
use an injected SQLite executor and do not claim to verify native encryption.
`flutter test test/data/services/sqlcipher_executor_test.dart` also verifies
real encryption through the same Drift executor on the host platform.
Release/device timings must be measured separately.

## Authora website

The static product website and legal pages live in [site/index.html](site/index.html).
Preview locally:

```sh
python3 -m http.server 8765 --directory site
```

Open `http://localhost:8765`. No package installation or build step is needed.
For Vercel, use the repository root as the project Root Directory. The
[Vercel configuration](vercel.json) serves `site` and skips builds when that
folder has no changes in the latest commit.
For GitHub Pages, use a GitHub Actions deployment that uploads the `site` folder
as the Pages artifact. Branch-based publishing only supports the repository root
or a folder named `docs`.

Before public release, add verified download URLs, the developer name, and a
public support email and donation URL to the `release` object in `site/assets/site.js`. For legal
pages to include contact details even with JavaScript disabled, replace the
`support-contact` paragraphs in `site/privacy.html` and `site/terms.html` too.
Once the public website URL is confirmed, add absolute canonical and Open Graph
URLs, make social image URLs absolute, and generate the sitemap for that domain.
Page titles, descriptions, crawler directives, and social-card metadata are
already included in each HTML page.

The website has no analytics or third-party runtime assets. Hosting-provider
request logs are disclosed in the privacy policy. Keep those disclosures aligned
with the hosting service you choose.

The product images are unedited native screenshots captured from the iPhone 18 Pro
iOS simulator. They show fictitious accounts backed by public demonstration keys.
The website offers Light, Dark, and System appearance, remembers the choice locally,
and matches the home, security, and backup screenshots to the resolved theme.
Capture details are in `site/assets/screenshots.json`; no screenshot fixture is
compiled into the production app.

## License

Authora is licensed under the [MIT License](LICENSE).
Third-party assets retain their respective licenses, including the
[website icons](site/assets/LICENSE-icons.txt).

## Linux and Windows encrypted builds

The account vault uses Drift NativeDatabase with bundled SQLCipher on Android,
iOS, macOS, Linux, and Windows through the
`sqlite3` native-assets hook in `pubspec.yaml`. Keep that hook configuration:
plain system SQLite cannot open the encrypted vault. The initial build needs
network access to fetch the package's checksum-verified native binary; installed
apps run offline and require no separate SQLCipher installation.

Build on the matching operating system with Flutter's desktop prerequisites.
Linux also needs the development packages used by `flutter_secure_storage`
(on Ubuntu: `libsecret-1-dev`, in addition to Flutter's GTK build dependencies).

On Linux:

```sh
flutter pub get
flutter test integration_test/sqlcipher_storage_test.dart -d linux
flutter build linux --release
```

On Windows (with Visual Studio's Desktop development with C++ workload):

```powershell
flutter pub get
flutter test integration_test/sqlcipher_storage_test.dart -d windows
flutter build windows --release
```

The native integration test checks encrypted file contents, correct-key reopen,
wrong-key rejection, transaction rollback, and account-store migration/unlock.
Run it on each target before distribution.

Distribute the **entire** Linux `build/linux/<architecture>/release/bundle/`
or Windows `build/windows/<architecture>/runner/Release/` directory, including
native libraries and `data/`, rather than only the executable. Include the
SQLCipher and OpenSSL license notices with your distribution alongside Flutter's
third-party notices.
Linux users need a working desktop keyring for secure credential storage.
