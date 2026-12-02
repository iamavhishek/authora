import 'dart:io';

import 'package:authora/data/services/secure_account_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Verifies that a value written through [SecureAccountStore.legacyStorage]
/// (Secure Enclave + unlocked_this_device, no accessControlFlags) can be read
/// back through the default store used by `SecurityService`.
///
/// This is a diagnostic test for audit item 27: it reports how long the
/// cross-store read takes so a hidden Face ID/passcode prompt is visible. It
/// does not change any storage option.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test(
    'legacyStorage and the default store see the same password marker',
    () async {
      const key = SecureAccountStore.passwordProtectionKey;
      const probe = 'true';

      // The default store is constructed exactly like SecurityService's
      // default, with no iOS options.
      const defaultStorage = FlutterSecureStorage(
        aOptions: AndroidOptions(resetOnError: false, migrateWithBackup: true),
        mOptions: MacOsOptions(usesDataProtectionKeychain: false),
      );

      final original = await SecureAccountStore.legacyStorage.read(key: key);
      try {
        await SecureAccountStore.legacyStorage.write(key: key, value: probe);
        final watch = Stopwatch()..start();
        final actual = await defaultStorage.read(key: key);
        watch.stop();
        debugPrint(
          'Cross-store keychain read took ${watch.elapsedMilliseconds} ms '
          '(${watch.elapsedMicroseconds} µs)',
        );
        expect(
          actual,
          probe,
          reason:
              'Read through the default SecurityService store did not match '
              'the value written through SecureAccountStore.legacyStorage. '
              'Elapsed ${watch.elapsedMilliseconds} ms; a long duration or a '
              'null result usually means an unexpected user-presence prompt, a '
              'missing item, or a Keychain option mismatch.',
        );
      } finally {
        await SecureAccountStore.legacyStorage.delete(key: key);
        try {
          await defaultStorage.delete(key: key);
        } catch (_) {
          // Best effort: the default store may hold the same item.
        }
        if (original != null) {
          await SecureAccountStore.legacyStorage.write(
            key: key,
            value: original,
          );
        }
      }
    },
    skip: Platform.isIOS
        ? false
        : 'iOS Keychain only. Run this test on a physical iPhone.',
  );
}
