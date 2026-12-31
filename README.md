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
  <img src="sore_assets/ios/screenshots/02-security-light.png" width="30%" alt="Authora security settings with screen lock and biometrics">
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
- Light, dark and system appearance.
- Hide verification codes and optionally show the next TOTP code (off by default).
- Tap an account to copy its code (on by default; can be turned off). Copying while
  codes are hidden is off until enabled with authentication.
- Sort accounts by name or added date, newest or oldest first.
- Trash with restoration and explicit permanent deletion.
- Multi-step onboarding with required vault password setup, language, theme, and security preferences.
- Password-encrypted `.authora` backups with import previews.

## Supported account types

| Type | Algorithm | Output | Timing |
| --- | --- | --- | --- |
| TOTP | SHA-1, SHA-256, SHA-512 | 6–10 digits | Configurable 15–300 seconds |
| HOTP | SHA-1, SHA-256, SHA-512 | 6–8 digits | Explicit counter advance |
| Steam Guard | SHA-1 | 5 characters | 30 seconds |

HOTP counters advance only on an explicit generation action, not refreshes or
timer ticks. The updated counter is saved before its code is revealed.

Steam support is limited to offline login codes. Server enrollment, trade
confirmations, and market confirmations are not supported.

### Import compatibility

- Standard `otpauth://totp/…` and `otpauth://hotp/…` URIs, including issuer-less
  and service-only labels. HOTP imports require a counter.
- Steam TOTP URIs identified by `encoder=steam`, a `steam` parameter, or the
  Steam issuer. Review the detected type before importing. These use Base32
  secrets; direct Steam/manual enrollment accepts Base64 shared secrets.
- Base32 setup keys can include whitespace and hyphen separators.

Keys weaker than 128 bits can be imported only after an explicit warning.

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

If the app sandbox is removed while the iOS Keychain survives (a reinstall on
iOS), or the encrypted database file is otherwise lost, the SQLCipher key can
remain without a database. Authora treats that as orphaned only when the key
exists, the database file does not, and no legacy payload exists. The lock
screen then explains the state and offers a reset instead of an unlock that can
never succeed. The reset clears the leftover security settings (app lock,
biometric flag, onboarding flag, remembered unlock credential and the
orphaned key) so onboarding can run again; theme, language and appearance are
kept. Saved accounts cannot be recovered from that install and must be restored
from a `.authora` backup.

Authora restores access at startup and after background locking according to the
selected app-lock method (see remembered-unlock behavior below). Leaving the app
while it is unlocked starts a short 30-second grace period: the vault key and the
current screen stay in memory, and the screen is replaced by an opaque cover so
nothing is visible; this lets you copy a setup key in another app without
discarding the form. Returning within 30 seconds resumes silently; after 30
seconds the vault is locked and the normal unlock prompt runs. A screen-off or a
locked device counts as leaving the app, and an in-progress native picker or
system prompt is capped at five minutes before the same lock. Expiry uses both
wall-clock and a monotonic clock, so moving the device clock backwards or
forwards cannot extend the window. Keeping keys in memory for that window is a
deliberate usability trade-off.
Optional device authentication adds OS protection through Android Keystore or
Apple Keychain. App lock can be enabled with the phone's screen lock or
biometrics; a vault password alone can confirm sensitive actions but never enables app
lock. With app lock enabled, a screen-lock-only phone (PIN, pattern, or password)
can open Authora and confirm imports, exports, QR display, credential changes,
hidden codes, and account names. On Android 11 and later the protected convenience credential
accepts strong biometrics or the device credential; on Android 9-10 it needs a
strong biometric, and older Android versions cannot create these keys, so the
vault password is requested instead. Records written by earlier versions keep
unlocking from their original storage; a new credential is written to the
device-auth namespace and the old entry is removed. Disabling device
authentication preserves password protection. Migration verifies the new
payload before committing; cached keys and the session password are cleared
when account access is revoked.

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

Authentication is coordinated by `AuthBloc`: startup unlock, vault-password fallback, and
lifecycle locking share one session. First-run vault-password setup is persisted
through `SecurityMutationBloc` and refreshes that session. `SecurityQueryBloc`
loads preferences without initiating authentication. Native authentication
prompts temporarily hide the app while preserving the current form. A real
background transition starts the 30-second grace window before locking the vault
and invalidating pending unlock work; a native prompt that stays open past five
minutes locks the same way. Android password setup performs one protected write
and checks its presence without a second authenticated read.

Legacy vault migration and backup AES-GCM encryption/decryption and PBKDF2
password derivation run in `compute` workers using Dart cryptography. Native
SQLCipher handles current account storage. Secure storage and biometric
prompts stay on the root isolate. Existing vault and backup formats remain
compatible, and background locks invalidate pending crypto results.

Password setup opens on its own screen after the onboarding pages. The vault
password encrypts the account key and `.authora` exports. With app lock disabled,
the vault password is required on every open and before every sensitive action;
no reusable credential is stored.

App lock uses the phone's screen lock or biometrics. On Android/iOS the
database-key credential is stored in native authentication-protected storage;
retrieving it requires an authenticated cryptographic operation. On platforms
without supported protected storage, the vault password is requested on each
unlock and no reusable password is retained on disk. The vault password is also
the only method when app lock is off. There is no separate app PIN. Upgrading
from a build that used an app PIN removes the PIN and turns app lock off; enable
screen lock or biometrics in Settings to restore app lock.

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
npx serve -l 8765 site
```

Open `http://localhost:8765`. There is no build step. Page addresses have no
`.html`, so preview with a server that supports clean URLs, as `serve` does.
For Vercel, use `site` as the project Root Directory. Vercel reads redirects,
cache headers, and the build-skip rule from [site/vercel.json](site/vercel.json).
The [vercel.json](vercel.json) in the repository root applies only if the Root
Directory is the repository root.
For GitHub Pages, use a GitHub Actions deployment that uploads the `site` folder
as the Pages artifact. Branch-based publishing only supports the repository root
or a folder named `docs`.

The Google Play link is in `site/index.html`. Set the developer name, support
email, and donation URL in the `release` object in `site/assets/site.js`. For legal
pages to include contact details even with JavaScript disabled, replace the
`support-contact` paragraphs in `site/privacy.html` and `site/terms.html` too.
Canonical URLs, Open Graph metadata, and structured data use
`https://authora.abhishekd.com.np`. When adding, removing, or substantially
changing a page, update `site/sitemap.xml` and its `lastmod`. If the domain
changes, update the HTML heads, `site/robots.txt`, and `site/sitemap.xml`.
Page titles, descriptions, crawler directives, and social-card metadata are
already included in each HTML page.

The website has no analytics or third-party runtime assets. Hosting-provider
request logs are disclosed in the privacy policy. Keep those disclosures aligned
with the hosting service you choose.

The product images are native screenshots captured from the iPhone 18 Pro
iOS simulator and converted to WebP. They show fictitious accounts backed by public demonstration keys.
The website offers Light, Dark, and System appearance, remembers the choice locally,
and matches the home, security, and backup screenshots to the resolved theme.
Capture details are in `site/assets/screenshots.json`; no screenshot fixture is
compiled into the production app.
`site/404.html` is marked noindex, stays out of the sitemap, and must use root-absolute URLs because it is served at any URL depth.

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
