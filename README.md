# Tokn

An offline Flutter authenticator. Android application ID and Apple bundle ID:
`np.com.abhishekd.tokn`.

## Account protection

Enabling device authentication migrates account data to an AES-256-GCM vault.
Its key requires OS authentication through Android Keystore or Apple Keychain.
Migration verifies the new payload before committing; disabling authentication
rotates the key back to device-protected storage. Cached key bytes are cleared
when account access is revoked. Devices without configured device security
cannot enable authenticated storage.

Screen privacy blocks captures on Android and covers app-switcher previews on
iOS. Unsupported platforms show the control as unavailable.

Changing an existing app's application/bundle ID creates a separate installation;
account data from the old ID does not transfer automatically.

## Production signing

Android release builds never fall back to the debug key. Create a private
release keystore, copy `android/key.properties.example` to
`android/key.properties`, and supply the real values locally or through CI.
The real properties file and keystores are excluded from Git.

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
