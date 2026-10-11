# Repeated QR import regression

The Android stress test uses 100 synthetic accounts with different issuers,
labels, keys, SHA1/SHA256/SHA512 algorithms, six/eight digit codes, TOTP periods,
and HOTP counters. It keeps data in a separate encrypted Drift database and does
not add accounts to the user's vault.

Two failures were reproduced on the connected Android phone:

- The earlier implementation used native AES-GCM once ciphertext reached the
  cryptography plugin's 2,000-byte threshold. Native decryption can return a
  read-only byte view. Overwriting it during cleanup threw `Unsupported
  operation: Cannot modify an unmodifiable list`. Vault and legacy credential
  decryption now copy the result into an owned writable buffer before cleanup.
- The scan screen supplies a custom `MobileScannerController`. The package
  observes app lifecycle only for internally owned controllers, so our camera
  was not paused or restarted. The scan screen now observes lifecycle and
  serializes camera stop/start operations.

The host stress test checks encrypted writes, invalid and duplicate QR recovery,
20/40/100 account checkpoints, code generation, and reopening the database.
The Android test renders actual QR PNGs, decodes them using the native scanner,
passes those native results through the scan screen's detection callback, taps
Import, and repeats the camera open/close cycle 100 times. At 20, 40 and 100 it
also tests inactive/resumed camera transitions. This tests native decoding and
camera lifecycle; it does not simulate light entering the physical camera.

Run:

```sh
flutter test test/presentation/authenticator/bloc/qr_import_stress_test.dart
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/qr_import_stress_test.dart -d DEVICE_ID
```

After device integration tests, rebuild/install `lib/main.dart` to restore the
normal application executable. The test fixture uses only public synthetic keys.

Validation: the host test passed all 100 imports and database reopen checks.
The Android test passed 20, 40 and 100 native decode/camera/import cycles,
finishing the 100 cycles in 92.6 seconds. All 41 relevant vault/enrollment tests
and the scanner widget checks passed; static analysis was clean and the normal
Android debug APK built successfully.

A subsequent compute refactor moves AES-GCM encryption/decryption, UTF-8
conversion, backup envelope processing, and PBKDF2 derivation into worker
isolates. Secure-storage and biometric operations stay on the root isolate.
Compatibility and responsiveness checks passed (33 crypto/vault tests plus
nine PIN/biometric tests); the Android 100-cycle test passed again in 91.0
seconds with the worker implementation.
