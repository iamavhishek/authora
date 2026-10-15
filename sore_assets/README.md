# Authora store assets

## Android

- `android/app-icon-512.png`: Google Play icon, 512 × 512, 32-bit RGBA PNG.
- `android/feature-graphic-1024x500.png`: feature graphic, 1024 × 500, 24-bit RGB PNG.

- `android/screenshots/`: four 1080 × 1920 Google Play graphics showing offline
  codes, security controls, encrypted backups, and dark appearance.
- `android/source/android-*.png`: original 1080 × 2340 captures from a Samsung
  Galaxy S25 Ultra (SM-S938B), using the real Flutter screens with fictional
  example.com accounts and public test secrets. Online service icons are off.
- `android/preview.png`: contact sheet of the four Android graphics.

The capture-only entry point is `tool/store_capture.dart`; it uses the existing
test harness and in-memory demo data, without changing the production entry point.

## iOS

- `ios/app-icon-1024.png`: square 1024 × 1024 icon with no transparency.
- `ios/screenshots/`: six 1080 × 1920 promotional posters, light and dark.
- `ios/source/ios-*.png`: original 1206 × 2622 iPhone 18 Pro simulator captures.
- `ios/preview.png`: overview of the icon, feature graphic, and six posters.

The original captures show actual Flutter UI with public demonstration keys and
fictitious example.com accounts. For App Store submission, use screenshots sized
for the device class selected in App Store Connect; the portrait posters are
promotional graphics, not a claim of App Store dimension compliance.

## Asset sources

The graphics use the existing Authora logo, Clarity City font, and simulator
captures. The font license is in `site/assets/OFL-ClarityCity.txt`.
The exported PNGs require no generation scripts or dependencies to use.

Google Play specifications: https://support.google.com/googleplay/android-developer/answer/9866151
